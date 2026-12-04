function proxy --description "Manage terminal proxy"
    set -l helper "$__fish_config_dir/../shell/proxy"
    switch "$argv[1]"
        case on
            set -l urls ($helper resolve $argv[2..-1]); or return $status
            set -gx http_proxy $urls[1]
            set -gx https_proxy $http_proxy
            set -gx all_proxy $urls[2]
            $helper status enabled
        case off
            set -e https_proxy http_proxy all_proxy
            $helper status disabled
        case ''
            $helper status
        case '*'
            $helper $argv
    end
end
