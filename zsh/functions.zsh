mkcd() {
    mkdir -p -- "$1" && builtin cd -- "$1"
}

# Match the Fish command: HTTP on PORT and SOCKS5 on PORT+1 unless specified.
proxy() {
    local usage='Usage: proxy | proxy on PORT [SOCKS_PORT] | proxy off'
    case ${1:-} in
        on)
            if (( $# < 2 || $# > 3 )) || [[ $2 != <1-65535> ]]; then
                print -u2 -r -- "$usage"
                return 2
            fi
            local http_port=$(( 10#$2 ))
            local socks_port=${3-$(( http_port + 1 ))}
            if [[ $socks_port != <1-65535> ]]; then
                print -u2 'SOCKS_PORT must be between 1 and 65535'
                return 2
            fi
            export http_proxy="http://127.0.0.1:$http_port"
            export https_proxy="$http_proxy"
            export all_proxy="socks5://127.0.0.1:$(( 10#$socks_port ))"
            ;;
        off) unset http_proxy https_proxy all_proxy ;;
        help) print -r -- "$usage"; return ;;
        '') ;;
        *) print -u2 -r -- "$usage"; return 2 ;;
    esac
    printf 'HTTP: %s\nHTTPS: %s\nSOCKS5: %s\n' \
        "${http_proxy:-(not set)}" "${https_proxy:-(not set)}" "${all_proxy:-(not set)}"
}
