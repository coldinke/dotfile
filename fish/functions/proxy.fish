function proxy --description "Manage terminal proxy"
    set -l helper "$__fish_config_dir/../shell/proxy"
    switch "$argv[1]"
        case on
            set -l urls ($helper $argv); or return $status
            set -gx http_proxy $urls[1]
            set -gx https_proxy $http_proxy
            set -gx all_proxy $urls[2]
        case off
            set -e https_proxy http_proxy all_proxy
        case '*'
            $helper $argv
            return $status
    end
    $helper
end
