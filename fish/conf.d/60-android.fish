if test -d "$HOME/Library/Android/sdk"
    set -gx ANDROID_HOME "$HOME/Library/Android/sdk"
else if test -d "$HOME/Android/Sdk"
    set -gx ANDROID_HOME "$HOME/Android/Sdk"
end

if set -q ANDROID_HOME
    test -d "$ANDROID_HOME/platform-tools"; and fish_add_path -g "$ANDROID_HOME/platform-tools"
    test -d "$ANDROID_HOME/emulator"; and fish_add_path -g "$ANDROID_HOME/emulator"
    test -d "$ANDROID_HOME/cmdline-tools/latest/bin"; and fish_add_path -g "$ANDROID_HOME/cmdline-tools/latest/bin"
end
