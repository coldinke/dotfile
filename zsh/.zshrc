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

source "$ZSH_HOME/functions.zsh"
bindkey -e
setopt prompt_subst
dotfiles_git_prompt() {
    local branch
    branch=$(command git symbolic-ref --quiet --short HEAD 2>/dev/null) || return
    printf '%%F{magenta}(%s)%%f' "${branch//\%/%%}"
}
PROMPT='%F{green}%1~%f > '
RPROMPT='$(dotfiles_git_prompt)'

# Load the same command defaults as Fish, after optional plugin aliases.
dotfiles_root=${ZSH_HOME:h}
dotfiles_path() {
    [[ -d "$1" ]] || return 0
    typeset -gU path
    path=("$1" "${path[@]}")
}
dotfiles_default() {
    (( ${+parameters[$1]} )) || export "$1=$2"
}
dotfiles_alias() {
    alias -- "$1=$2"
}
source "$dotfiles_root/shell/common"
unfunction dotfiles_path dotfiles_default dotfiles_alias
unset dotfiles_root

# Fuzzy finder (Ctrl+T files, Alt+C dirs), structured history (Ctrl+R), and smart jump (z)
# Order matters: load fzf first so Atuin overrides Ctrl+R when present; falls back to fzf Ctrl+R otherwise.
if command -v fzf >/dev/null 2>&1; then
    source <(fzf --zsh)
fi
command -v atuin >/dev/null 2>&1 && eval "$(atuin init zsh --disable-up-arrow)"
command -v zoxide >/dev/null 2>&1 && eval "$(zoxide init zsh)"

if command -v pyenv >/dev/null 2>&1; then
    eval "$(pyenv init - zsh)"
fi
if [[ -f /opt/homebrew/Caskroom/miniconda/base/etc/profile.d/conda.sh ]]; then
    source /opt/homebrew/Caskroom/miniconda/base/etc/profile.d/conda.sh
fi

# SDKMAN initialization
export SDKMAN_DIR="${SDKMAN_DIR:-$HOME/.sdkman}"
[[ -s "$HOME/.sdkman/bin/sdkman-init.sh" ]] && source "$HOME/.sdkman/bin/sdkman-init.sh"

# Local tool environments (uv / cargo / rustup)
[[ -f "$HOME/.local/bin/env" ]] && . "$HOME/.local/bin/env"

# Machine-local & work overrides (ignored by Git)
[[ -f "$ZSH_HOME/local.zsh" ]] && source "$ZSH_HOME/local.zsh"
