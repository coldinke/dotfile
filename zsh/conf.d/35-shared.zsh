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
