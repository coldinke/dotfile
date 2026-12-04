set -l dotfiles_root (path dirname "$__fish_config_dir")
function dotfiles_path
    test -d "$argv[1]"; and fish_add_path --global --move --path "$argv[1]"
end
function dotfiles_default
    set -q $argv[1]; or set -gx $argv[1] "$argv[2]"
end
function dotfiles_alias
    alias "$argv[1]" "$argv[2]"
end
source "$dotfiles_root/shell/common"
functions --erase dotfiles_path dotfiles_default dotfiles_alias
