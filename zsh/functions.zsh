mkcd() {
    mkdir -p -- "$1" && builtin cd -- "$1"
}

proxy() {
    local helper="$ZSH_HOME/../shell/proxy" urls
    case ${1:-} in
        on)
            urls=$("$helper" "$@") || return
            export http_proxy="${urls%%$'\n'*}"
            export https_proxy="$http_proxy"
            export all_proxy="${urls#*$'\n'}"
            ;;
        off) unset http_proxy https_proxy all_proxy ;;
        *) "$helper" "$@"; return ;;
    esac
    "$helper"
}
