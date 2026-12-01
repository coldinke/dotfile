function mkcd
    mkdir -p -- "$argv[1]"; and builtin cd -- "$argv[1]"
end

if status is-interactive
    function fish_prompt
        set -l directory (path basename "$PWD")
        test "$PWD" = "$HOME"; and set directory '~'
        printf '%s%s%s > ' (set_color green) "$directory" (set_color normal)
    end
    function fish_right_prompt
        set -l branch (command git symbolic-ref --quiet --short HEAD 2>/dev/null); or return
        printf '%s(%s)%s' (set_color magenta) "$branch" (set_color normal)
    end
end

# Machine-local overrides load after the shared defaults.
if test -f "$__fish_config_dir/local.fish"
    source "$__fish_config_dir/local.fish"
end
