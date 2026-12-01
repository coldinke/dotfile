# Homebrew (macOS Apple Silicon & Intel)
if test -x /opt/homebrew/bin/brew
    eval (/opt/homebrew/bin/brew shellenv)
else if test -x /usr/local/bin/brew
    eval (/opt/homebrew/bin/brew shellenv 2>/dev/null; or /usr/local/bin/brew shellenv)
end

# User local binaries
fish_add_path -g "$HOME/.local/bin"
fish_add_path -g /usr/local/bin

# OrbStack (macOS)
test -d "$HOME/.orbstack/bin"; and fish_add_path -g "$HOME/.orbstack/bin"

# Go & Rust
test -n "$GOPATH" -a -d "$GOPATH/bin"; and fish_add_path -g "$GOPATH/bin"
test -d "$HOME/.cargo/bin"; and fish_add_path -g "$HOME/.cargo/bin"

# Antigravity CLI
test -d "$HOME/.antigravity/antigravity/bin"; and fish_add_path -g "$HOME/.antigravity/antigravity/bin"
