if (( $+commands[fd] )); then
    export FZF_DEFAULT_COMMAND="${FZF_DEFAULT_COMMAND-fd --type f --hidden --follow --exclude .git}"
    export FZF_CTRL_T_COMMAND="${FZF_CTRL_T_COMMAND-$FZF_DEFAULT_COMMAND}"
    export FZF_ALT_C_COMMAND="${FZF_ALT_C_COMMAND-fd --type d --hidden --follow --exclude .git}"
fi
if [[ -z ${FZF_DEFAULT_OPTS+x} ]]; then
    export FZF_DEFAULT_OPTS='--height=40% --layout=reverse --border=rounded'
fi
if (( $+commands[bat] )) && [[ -z ${FZF_CTRL_T_OPTS+x} ]]; then
    export FZF_CTRL_T_OPTS="--preview 'bat -n --color=always -- {}'"
fi
if (( $+commands[tree] )) && [[ -z ${FZF_ALT_C_OPTS+x} ]]; then
    export FZF_ALT_C_OPTS="--preview 'tree -C -- {} | head -50'"
fi

fe() {
    local file
    local -a preview
    (( $+commands[bat] )) && preview=(--preview 'bat -n --color=always -- {}')
    file=$(fzf "${preview[@]}") || return
    "${EDITOR:-vim}" -- "$file"
}

fco() {
    local ref
    ref=$(git for-each-ref --sort=-committerdate --format='%(if)%(symref)%(then)%(else)%(refname)%(end)' refs/heads refs/remotes |
        sed '/^$/d' | fzf --preview 'git log --oneline -10 {} --') || return
    if [[ $ref == refs/heads/* ]]; then
        git switch -- "${ref#refs/heads/}"
    else
        git switch --track -- "$ref"
    fi
}
