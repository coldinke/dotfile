function proxy --description "Manage terminal proxy"
    set -l color_title (set_color brblue)
    set -l color_ok (set_color green)
    set -l color_warn (set_color yellow)
    set -l color_err (set_color red)
    set -l color_off (set_color brblack)
    set -l color_value (set_color cyan)
    set -l color_reset (set_color normal)

    set -l usage "Usage:
  proxy                      show current proxy status
  proxy on PORT [SOCKS_PORT] enable proxy (HTTP=PORT, SOCKS5 defaults to PORT+1)
  proxy off                  disable proxy"

    switch "$argv[1]"
        case on
            if test (count $argv) -lt 2
                printf "%s[ERR]%s No port provided\n" "$color_err" "$color_reset"
                echo "$usage"
                return 2
            end

            set -l port "$argv[2]"
            if not string match -rq '^[0-9]+$' -- "$port"
                printf "%s[ERR]%s Invalid port: %s\n" "$color_err" "$color_reset" "$port"
                return 2
            end

            if test "$port" -lt 1 -o "$port" -gt 65535
                printf "%s[ERR]%s Port out of range: %s (1-65535)\n" "$color_err" "$color_reset" "$port"
                return 2
            end

            set -l socks_port
            if test (count $argv) -ge 3
                set socks_port "$argv[3]"
                if not string match -rq '^[0-9]+$' -- "$socks_port"
                    or test "$socks_port" -lt 1 -o "$socks_port" -gt 65535
                    printf "%s[ERR]%s Invalid SOCKS5 port: %s (1-65535)\n" "$color_err" "$color_reset" "$socks_port"
                    return 2
                end
            else
                if test "$port" -ge 65535
                    printf "%s[ERR]%s Default SOCKS5 port (PORT+1) exceeds 65535; pass explicit SOCKS_PORT\n" "$color_err" "$color_reset"
                    return 2
                end
                set socks_port (math "$port + 1")
            end

            set -gx https_proxy "http://127.0.0.1:$port"
            set -gx http_proxy "http://127.0.0.1:$port"
            set -gx all_proxy "socks5://127.0.0.1:$socks_port"
            printf "%s[OK]%s Proxy enabled (HTTP: 127.0.0.1:%s, SOCKS5: 127.0.0.1:%s)\n" "$color_ok" "$color_reset" "$port" "$socks_port"

        case off
            set -e https_proxy http_proxy all_proxy
            printf "%s[OK]%s Proxy disabled\n" "$color_ok" "$color_reset"

        case ''

        case '*'
            printf "%s[WARN]%s Unknown argument: %s\n" "$color_warn" "$color_reset" "$argv[1]"
            echo "$usage"
            return 1
    end

    set -l http_value "$http_proxy"
    set -l https_value "$https_proxy"
    set -l all_value "$all_proxy"

    set -l http_color "$color_off"
    set -l https_color "$color_off"
    set -l all_color "$color_off"

    set -l enabled_count 0

    if test -n "$http_value"
        set enabled_count (math "$enabled_count + 1")
        set http_color "$color_value"
    else
        set http_value "(not set)"
    end

    if test -n "$https_value"
        set enabled_count (math "$enabled_count + 1")
        set https_color "$color_value"
    else
        set https_value "(not set)"
    end

    if test -n "$all_value"
        set enabled_count (math "$enabled_count + 1")
        set all_color "$color_value"
    else
        set all_value "(not set)"
    end

    set -l state_text "OFF"
    set -l state_color "$color_off"

    if test "$enabled_count" -eq 3
        set state_text "ON"
        set state_color "$color_ok"
    else if test "$enabled_count" -gt 0
        set state_text "PARTIAL"
        set state_color "$color_warn"
    end

    printf "%sProxy%s: %s%s%s (%s/3)\n" "$color_title" "$color_reset" "$state_color" "$state_text" "$color_reset" "$enabled_count"
    printf "  %-8s %s%s%s\n" "http:" "$http_color" "$http_value" "$color_reset"
    printf "  %-8s %s%s%s\n" "https:" "$https_color" "$https_value" "$color_reset"
    printf "  %-8s %s%s%s\n" "socks5:" "$all_color" "$all_value" "$color_reset"
end
