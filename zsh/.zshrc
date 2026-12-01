# Amazon Q pre block. Keep at the top of this file.
[[ -f "${HOME}/Library/Application Support/amazon-q/shell/zshrc.pre.zsh" ]] && builtin source "${HOME}/Library/Application Support/amazon-q/shell/zshrc.pre.zsh"

# Cross-platform PATH setup (Apple Silicon macOS / Intel macOS / Linux)
if [[ -d /opt/homebrew/bin ]]; then
    export PATH="/opt/homebrew/bin:/opt/homebrew/sbin:$PATH"
fi
export PATH="$HOME/.local/bin:$HOME/bin:/usr/local/bin:$PATH"

export ZSH_HOME="${ZDOTDIR:-$HOME/.config/zsh}"
if [[ -d /Applications/Ghostty.app/Contents/Resources/terminfo ]]; then
    if [[ :${TERMINFO_DIRS:-}: != *:/Applications/Ghostty.app/Contents/Resources/terminfo:* ]]; then
        export TERMINFO_DIRS="/Applications/Ghostty.app/Contents/Resources/terminfo:${TERMINFO_DIRS:-}"
    fi
fi
source "$ZSH_HOME/functions.zsh"
export ZSH="$ZSH_HOME/.oh-my-zsh"
export ZSH_CUSTOM="$ZSH_HOME/custom"

ZSH_THEME="robbyrussell"
CASE_SENSITIVE="true"
DISABLE_MAGIC_FUNCTIONS="true"

ZSH_CACHE_DIR="${XDG_CACHE_HOME:-$HOME/.cache}/zsh"
mkdir -p "$ZSH_CACHE_DIR"
ZSH_COMPDUMP="$ZSH_CACHE_DIR/.zcompdump"

plugins=(
    git
    zsh-autosuggestions
    zsh-syntax-highlighting
)

if [[ -f "$ZSH/oh-my-zsh.sh" ]]; then
    zstyle ':omz:update' mode disabled
    source "$ZSH/oh-my-zsh.sh"
fi

# Fuzzy finder (Ctrl+T files, Alt+C dirs), structured history (Ctrl+R), and smart jump (z)
# Order matters: load fzf first so Atuin overrides Ctrl+R when present; falls back to fzf Ctrl+R otherwise.
if command -v fzf >/dev/null 2>&1; then
    source "$ZSH_HOME/fzf.zsh"
    source <(fzf --zsh)
fi
command -v atuin >/dev/null 2>&1 && eval "$(atuin init zsh --disable-up-arrow)"
command -v zoxide >/dev/null 2>&1 && eval "$(zoxide init zsh)"

# Preferred editor for local and remote sessions
if [[ -n "${SSH_CONNECTION:-}" ]] && command -v nvim >/dev/null 2>&1; then
    export EDITOR='nvim'
else
    export EDITOR='vim'
fi

# Modern CLI replacements (graceful fallback on minimal machines)
command -v bat >/dev/null 2>&1 && alias cat="bat --paging=never --style=plain"
if command -v eza >/dev/null 2>&1; then
    alias ls="eza --icons"
    alias ll="eza -la --icons --git"
    alias lt="eza --tree --level=2 --icons"
else
    alias ll="ls -al"
fi
command -v dust >/dev/null 2>&1 && alias du="dust"
command -v duf >/dev/null 2>&1 && alias df="duf"

# Connect to remote host (e.g. via Tailscale) and attach/create tmux session
tssh() {
    if [[ $# -lt 1 ]]; then
        echo "Usage: tssh <host> [session-name]" >&2
        return 1
    fi
    local host="$1"
    local session="${2:-main}"
    ssh -t "$host" "tmux new-session -A -s ${session}"
}

# SDKMAN initialization
export SDKMAN_DIR="$HOME/.sdkman"
[[ -s "$HOME/.sdkman/bin/sdkman-init.sh" ]] && source "$HOME/.sdkman/bin/sdkman-init.sh"

# Local tool environments (uv / cargo / rustup)
[[ -f "$HOME/.local/bin/env" ]] && . "$HOME/.local/bin/env"

# Machine-local & work overrides (ignored by Git)
[[ -f "$ZSH_HOME/local.zsh" ]] && source "$ZSH_HOME/local.zsh"
