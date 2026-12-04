# Fuzzy finder (Ctrl+T files, Alt+C dirs), structured history (Ctrl+R), and smart jump (z)
# Order matches Zsh 40-tools.zsh: fzf first so Atuin overrides Ctrl+R when present.
command -q fzf; and fzf --fish | source
command -q atuin; and atuin init fish --disable-up-arrow | source
command -q zoxide; and zoxide init fish | source

# Language & runtime managers
if command -q pyenv
    pyenv init - fish | source
end
set -l conda_fish /opt/homebrew/Caskroom/miniconda/base/etc/fish/conf.d/conda.fish
if test -f "$conda_fish"
    source "$conda_fish"
end
set -q SDKMAN_DIR; or set -gx SDKMAN_DIR "$HOME/.sdkman"
for bin_dir in "$SDKMAN_DIR"/candidates/*/current/bin
    fish_add_path --global --path "$bin_dir"
end

# Optional host toolchains
if test -f "$HOME/.orbstack/shell/init.fish"
    source "$HOME/.orbstack/shell/init.fish" 2>/dev/null; or true
end
