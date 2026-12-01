# Fuzzy finder (Ctrl+T files, Alt+C dirs), structured history (Ctrl+R), and smart jump (z)
# Order matters: load fzf first so Atuin overrides Ctrl+R when present.
command -q fzf; and fzf --fish | source
command -q atuin; and atuin init fish --disable-up-arrow | source
command -q zoxide; and zoxide init fish | source

# Pyenv
if command -q pyenv
    pyenv init - fish | source
end

# Conda (macOS Homebrew cask path)
set -l conda_fish /opt/homebrew/Caskroom/miniconda/base/etc/fish/conf.d/conda.fish
if test -f "$conda_fish"
    source "$conda_fish"
end

# pnpm
if test -d "$HOME/Library/pnpm"
    set -gx PNPM_HOME "$HOME/Library/pnpm"
    fish_add_path -g "$PNPM_HOME"
else if test -d "$HOME/.local/share/pnpm"
    set -gx PNPM_HOME "$HOME/.local/share/pnpm"
    fish_add_path -g "$PNPM_HOME"
end
