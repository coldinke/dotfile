# fish automatically loads modular snippets from ~/.config/fish/conf.d/*.fish
# Keep this file as a lightweight cross-platform entrypoint.

if test -x /opt/homebrew/bin/brew
    eval (/opt/homebrew/bin/brew shellenv)
else if test -x /usr/local/bin/brew
    eval (/opt/homebrew/bin/brew shellenv)
end

fish_add_path -g "$HOME/.local/bin"

# Fuzzy finder (Ctrl+T files, Alt+C dirs), structured history (Ctrl+R), and smart jump (z)
command -q fzf; and fzf --fish | source
command -q atuin; and atuin init fish --disable-up-arrow | source
command -q zoxide; and zoxide init fish | source

# Connect to remote host (e.g. via Tailscale) and attach/create tmux session
function tssh --description "SSH into host and attach or create tmux session"
    if test (count $argv) -lt 1
        echo "Usage: tssh <host> [session-name]" >&2
        return 1
    end
    set -l host $argv[1]
    set -l session "main"
    if test (count $argv) -ge 2
        set session $argv[2]
    end
    ssh -t "$host" "tmux new-session -A -s $session"
end

# Machine-local & work overrides (ignored by Git)
if test -f "$HOME/.config/fish/local.fish"
    source "$HOME/.config/fish/local.fish"
end
