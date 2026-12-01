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
  printf '\nexport ZDOTDIR="$HOME/.config/zsh"\n' >> "$ZSHENV"
fi

for legacy in .zshrc .zprofile .vimrc; do
  backup_path "$HOME/$legacy" "home/$legacy"
done

if [[ "$BACKED_UP" -eq 1 ]]; then
  echo "[dotfiles] Backed up pre-existing files to: $BACKUP_DIR"
fi
echo "[dotfiles] Ready in $CONFIG_DIR. Reload shell or run: exec zsh"
