# Completion cache isolated under XDG_CACHE_HOME
ZSH_CACHE_DIR="${XDG_CACHE_HOME:-$HOME/.cache}/zsh"
mkdir -p "$ZSH_CACHE_DIR"
autoload -Uz compinit
compinit -i -d "$ZSH_CACHE_DIR/.zcompdump"

# Fuzzy finder (Ctrl+T files, Alt+C dirs), structured history (Ctrl+R), and smart jump (z)
# Order matches Fish 40-tools.fish: fzf first so Atuin overrides Ctrl+R when present.
if command -v fzf >/dev/null 2>&1; then
    source <(fzf --zsh)
fi
command -v atuin >/dev/null 2>&1 && eval "$(atuin init zsh --disable-up-arrow)"
command -v zoxide >/dev/null 2>&1 && eval "$(zoxide init zsh)"

# Language & runtime managers
if command -v pyenv >/dev/null 2>&1; then
    eval "$(pyenv init - zsh)"
fi
if [[ -f /opt/homebrew/Caskroom/miniconda/base/etc/profile.d/conda.sh ]]; then
    source /opt/homebrew/Caskroom/miniconda/base/etc/profile.d/conda.sh
fi
export SDKMAN_DIR="${SDKMAN_DIR:-$HOME/.sdkman}"
[[ -s "$SDKMAN_DIR/bin/sdkman-init.sh" ]] && source "$SDKMAN_DIR/bin/sdkman-init.sh"

# Optional host toolchains
[[ -f "$HOME/.orbstack/shell/init.zsh" ]] && source "$HOME/.orbstack/shell/init.zsh" 2>/dev/null || :
[[ -f "$HOME/.local/bin/env" ]] && . "$HOME/.local/bin/env"

# Optional Fish-like interactive plugins (sourced last so syntax-highlighting wraps ZLE widgets)
for _zsh_plugin in zsh-autosuggestions zsh-syntax-highlighting; do
    for _zsh_prefix in "${HOMEBREW_PREFIX:-/opt/homebrew}/share" /usr/local/share /usr/share "$ZSH_HOME/plugins"; do
        if [[ -f "$_zsh_prefix/$_zsh_plugin/$_zsh_plugin.zsh" ]]; then
            source "$_zsh_prefix/$_zsh_plugin/$_zsh_plugin.zsh"
            break
        fi
    done
done
unset _zsh_plugin _zsh_prefix
