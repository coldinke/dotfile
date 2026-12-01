if not set -q GOPATH
    set -gx GOPATH "$HOME/go"
end

# Disable Kitty Keyboard Protocols
if not contains -- no-keyboard-protocols $fish_features
    set -Ua fish_features no-keyboard-protocols
end
