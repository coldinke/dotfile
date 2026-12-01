# Amazon Q pre block. Keep at the top of this file.
[[ -f "${HOME}/Library/Application Support/amazon-q/shell/zshrc.pre.zsh" ]] && builtin source "${HOME}/Library/Application Support/amazon-q/shell/zshrc.pre.zsh"

# Cross-platform PATH setup (Apple Silicon macOS / Intel macOS / Linux)
if [[ -d /opt/homebrew/bin ]]; then
    export PATH="/opt/homebrew/bin:/opt/homebrew/sbin:$PATH"
fi
export PATH="$HOME/.local/bin:$HOME/bin:/usr/local/bin:$PATH"

export ZSH_HOME="${ZDOTDIR:-$HOME/.config/zsh}"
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

# Initialize Starship prompt if installed
command -v starship >/dev/null 2>&1 && eval "$(starship init zsh)"

# Preferred editor for local and remote sessions
if [[ -n "${SSH_CONNECTION:-}" ]] && command -v nvim >/dev/null 2>&1; then
    export EDITOR='nvim'
else
    export EDITOR='vim'
fi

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
