# Disable Kitty Keyboard Protocols
if not contains -- no-keyboard-protocols $fish_features
    set -Ua fish_features no-keyboard-protocols
end

# Keep Fisher's autoloaded prompt (e.g. pure-fish/pure in functions/fish_prompt.fish) intact.
# Define a Pure-style ❯ fallback before 40-tools.fish (conda) on fresh hosts without Fisher plugins.
if status is-interactive; and not test -f "$__fish_config_dir/functions/fish_prompt.fish"
    function fish_prompt
        set -l last_status $status
        set -l home_re "^"(string escape --style=regex -- "$HOME")"(/|\$)"
        set -l dir (string replace -r $home_re '~$1' -- "$PWD")
        set -l git_info ""
        set -l branch (command git symbolic-ref --quiet --short HEAD 2>/dev/null; or command git rev-parse --short HEAD 2>/dev/null)
        if test -n "$branch"
            set -l dirty ""
            command git diff --no-ext-diff --quiet --exit-code 2>/dev/null
            and command git diff --no-ext-diff --cached --quiet --exit-code 2>/dev/null
            or set dirty "*"
            set git_info " "(set_color brblack)"$branch$dirty"(set_color normal)
        end
        set -l ssh_info ""
        if set -q SSH_CONNECTION
            set ssh_info (set_color brblack)(whoami)"@"(prompt_hostname)(set_color normal)" "
        end
        set -l sym_color magenta
        test $last_status -ne 0; and set sym_color red
        printf '%s%s%s%s%s\n%s❯%s ' "$ssh_info" (set_color blue) "$dir" (set_color normal) "$git_info" (set_color $sym_color) (set_color normal)
    end
end
