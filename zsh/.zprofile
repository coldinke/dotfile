# Amazon Q pre block. Keep at the top of this file.
[[ -f "${HOME}/Library/Application Support/amazon-q/shell/zprofile.pre.zsh" ]] && builtin source "${HOME}/Library/Application Support/amazon-q/shell/zprofile.pre.zsh"

# OrbStack command-line integration (macOS)
[[ -f "$HOME/.orbstack/shell/init.zsh" ]] && source "$HOME/.orbstack/shell/init.zsh" 2>/dev/null || :

export PATH="$HOME/.local/bin:$PATH"

# Machine-local login profile overrides (ignored by Git)
[[ -f "${ZDOTDIR:-$HOME/.config/zsh}/local.zprofile" ]] && source "${ZDOTDIR:-$HOME/.config/zsh}/local.zprofile"

# Amazon Q post block. Keep at the bottom of this file.
[[ -f "${HOME}/Library/Application Support/amazon-q/shell/zprofile.post.zsh" ]] && builtin source "${HOME}/Library/Application Support/amazon-q/shell/zprofile.post.zsh"
