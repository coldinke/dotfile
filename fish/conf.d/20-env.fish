# Disable Kitty Keyboard Protocols
if not contains -- no-keyboard-protocols $fish_features
    set -Ua fish_features no-keyboard-protocols
end
