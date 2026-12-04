export ZSH_HOME="${ZDOTDIR:-$HOME/.config/zsh}"

source "$ZSH_HOME/functions.zsh"

# Pure-style two-line ❯ prompt (mirrors pure-fish/pure without external theme overhead)
autoload -Uz add-zsh-hook
typeset -g _dotfiles_fresh_prompt=1
_dotfiles_prompt_precmd() {
    local branch dirty="" git_info="" ssh_info=""
    if branch=$(command git symbolic-ref --quiet --short HEAD 2>/dev/null || command git rev-parse --short HEAD 2>/dev/null); then
        command git diff --no-ext-diff --quiet --exit-code 2>/dev/null \
            && command git diff --no-ext-diff --cached --quiet --exit-code 2>/dev/null \
            || dirty="*"
        git_info=" %F{242}${branch//\%/%%}${dirty}%f"
    fi
    [[ -n "${SSH_CONNECTION:-}" ]] && ssh_info="%F{242}%n@%m%f "
    if (( _dotfiles_fresh_prompt )); then
        _dotfiles_fresh_prompt=0
    else
        print -rP -- ""
    fi
    print -rP -- "${ssh_info}%F{blue}%~%f${git_info}"
}
add-zsh-hook precmd _dotfiles_prompt_precmd
PROMPT='%(?.%F{magenta}.%F{red})❯%f '
RPROMPT=''

# Modular pipeline: 20-env -> 30-path -> 35-shared -> 40-tools -> 50-* (private overlay)
for _zsh_snippet in "$ZSH_HOME"/conf.d/*.zsh(N); do
    source "$_zsh_snippet"
done
unset _zsh_snippet

# Transitional fallback until zsh/local.zsh is migrated to zsh/conf.d/ or op
[[ -f "$ZSH_HOME/local.zsh" ]] && source "$ZSH_HOME/local.zsh"
