# fish automatically loads modular snippets from ~/.config/fish/conf.d/*.fish
# Keep this file as a lightweight cross-platform entrypoint.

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
