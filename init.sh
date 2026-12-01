#!/usr/bin/env bash
# One-command bootstrap for ~/.config in-place dotfiles repository.
# Usage:
#   curl -fsSL https://raw.githubusercontent.com/coldinke/dotfile/main/init.sh | bash

set -euo pipefail

CONFIG_DIR="${XDG_CONFIG_HOME:-$HOME/.config}"
REPO_URL="${DOTFILES_REPO:-https://github.com/coldinke/dotfile.git}"
BRANCH="${DOTFILES_BRANCH:-main}"
BACKUP_DIR="$CONFIG_DIR/.backup-$(date +%Y%m%d-%H%M%S)"
BACKED_UP=0

usage() {
  echo "Usage: bash init.sh [--shell fish|zsh]"
}

choice="${DOTFILES_SHELL:-}"
case "${1:-}" in
  --help|-h) usage; exit 0 ;;
  --shell) [[ $# -eq 2 ]] || { usage >&2; exit 2; }; choice="$2" ;;
  '') ;;
  *) usage >&2; exit 2 ;;
esac
if [[ -z "$choice" && $# -eq 0 && -t 1 ]] && ( : </dev/tty ) 2>/dev/null; then
  printf 'Login, Ghostty and tmux shell [fish/zsh, Enter to keep]: ' >/dev/tty
  IFS= read -r choice </dev/tty || choice=""
fi
shell_path=""
case "$choice" in
  fish|zsh)
    shell_path="$(type -P "$choice" || true)"
    if [[ -z "$shell_path" ]]; then
      for prefix in /opt/homebrew /usr/local; do
        if [[ -x "$prefix/bin/$choice" ]]; then
          shell_path="$prefix/bin/$choice"
          break
        fi
      done
    fi
    if [[ -z "$shell_path" ]]; then
      echo "[dotfiles] Install $choice before selecting it." >&2
      exit 1
    fi
    [[ "$shell_path" == /* && "$shell_path" != *$'\n'* && "$shell_path" != *$'\r'* ]] || {
      echo "[dotfiles] Expected a single absolute shell path." >&2
      exit 1
    }
    ;;
  '') [[ $# -eq 0 ]] || { usage >&2; exit 2; } ;;
  *) usage >&2; exit 2 ;;
esac

backup_path() {
  local target="$1"
  local rel_name="$2"
  if [[ -e "$target" || -L "$target" ]]; then
    mkdir -p "$(dirname "$BACKUP_DIR/$rel_name")"
    mv "$target" "$BACKUP_DIR/$rel_name"
    BACKED_UP=1
  fi
}

mkdir -p "$CONFIG_DIR"
cd "$CONFIG_DIR"

if [[ ! -d .git ]]; then
  git init -b "$BRANCH" >/dev/null 2>&1 || git init >/dev/null
  git remote add origin "$REPO_URL"
elif ! git remote get-url origin >/dev/null 2>&1; then
  git remote add origin "$REPO_URL"
fi

echo "[dotfiles] Fetching $REPO_URL ($BRANCH)..."
git fetch origin "$BRANCH"

if git rev-parse --verify HEAD >/dev/null 2>&1; then
  git pull --rebase --autostash origin "$BRANCH"
else
  # Back up any pre-existing untracked files that would conflict with initial checkout
  while IFS= read -r rel_file; do
    [[ -z "$rel_file" ]] && continue
    if [[ -e "$CONFIG_DIR/$rel_file" || -L "$CONFIG_DIR/$rel_file" ]]; then
      backup_path "$CONFIG_DIR/$rel_file" "config/$rel_file"
    fi
  done < <(git ls-tree -r --name-only "origin/$BRANCH")

  git checkout -B "$BRANCH" "origin/$BRANCH"
fi

# Point Zsh at ~/.config/zsh and archive legacy $HOME symlinks/files that shadow XDG
ZSHENV="$HOME/.zshenv"
if ! grep -qs 'ZDOTDIR=' "$ZSHENV" 2>/dev/null; then
  printf '\nexport ZDOTDIR="${XDG_CONFIG_HOME:-$HOME/.config}/zsh"\n' >> "$ZSHENV"
fi

for legacy in .zshrc .zprofile .vimrc; do
  backup_path "$HOME/$legacy" "home/$legacy"
done

if [[ -n "$shell_path" ]]; then
  # Keep generated preferences separate from user-maintained local overrides.
  tmux_pref=$(mktemp "$CONFIG_DIR/tmux/.shell.XXXXXX")
  ghostty_pref=$(mktemp "$CONFIG_DIR/ghostty/.shell.XXXXXX")
  trap 'rm -f "$tmux_pref" "$ghostty_pref"' EXIT
  escaped_path=${shell_path//\'/\'\\\'\'}
  printf "set -g default-shell '%s'\n" "$escaped_path" > "$tmux_pref"
  printf "command = direct:'%s' -l\n" "$escaped_path" > "$ghostty_pref"
  account=$(id -un)
  if [[ "$(uname -s)" == Darwin ]]; then
    login_shell=$(dscl /Search -read "/Users/$account" UserShell | sed 's/^UserShell: //')
  else
    login_shell=$(getent passwd "$account" | cut -d: -f7)
  fi
  if [[ "$login_shell" != "$shell_path" ]]; then
    if [[ -f /etc/shells ]] && ! grep -Fxq -- "$shell_path" /etc/shells; then
      echo "[dotfiles] Registering $shell_path in /etc/shells (requires sudo)."
      printf '%s\n' "$shell_path" | sudo tee -a /etc/shells >/dev/null
    fi
    echo "[dotfiles] Changing the login shell for $account to $shell_path."
    if ( : </dev/tty ) 2>/dev/null; then
      chsh -s "$shell_path" </dev/tty
    else
      chsh -s "$shell_path" </dev/null
    fi
  fi
  mv -f "$tmux_pref" "$CONFIG_DIR/tmux/selected-shell.conf"
  mv -f "$ghostty_pref" "$CONFIG_DIR/ghostty/selected-shell"
  echo "[dotfiles] Selected $shell_path. Start a new login session, reload Ghostty and reload running tmux servers."
fi

if [[ "$BACKED_UP" -eq 1 ]]; then
  echo "[dotfiles] Backed up pre-existing files to: $BACKUP_DIR"
fi
echo "[dotfiles] Ready in $CONFIG_DIR."
