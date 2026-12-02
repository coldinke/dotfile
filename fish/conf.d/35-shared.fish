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

# SDKMAN initializes Zsh natively. Expose the same selected binaries in Fish.
set -q SDKMAN_DIR; or set -gx SDKMAN_DIR "$HOME/.sdkman"
for bin_dir in "$SDKMAN_DIR"/candidates/*/current/bin
    fish_add_path --global --path "$bin_dir"
end

set -l terminfo /Applications/Ghostty.app/Contents/Resources/terminfo
if test -d "$terminfo"; and not contains -- "$terminfo" (string split : -- "$TERMINFO_DIRS")
    set -gx TERMINFO_DIRS "$terminfo:$TERMINFO_DIRS"
end
