# dotfiles (`~/.config`)

In-place XDG `~/.config` configuration for macOS & Linux.

## Quick Init 

```bash
curl -fsSL https://raw.githubusercontent.com/coldinke/dotfile/main/init.sh | bash
```
> SSH / Private repo: `curl -fsSL https://raw.githubusercontent.com/coldinke/dotfile/main/init.sh | DOTFILES_REPO=git@github.com:coldinke/dotfile.git bash`

## Daily Sync

```bash
git -C ~/.config pull --rebase   # Pull updates
git -C ~/.config status          # Audit local changes
```

## Tracked Configs & Local Overrides

`.gitignore` ignores everything (`/*`) except whitelisted files. Machine/work overrides stay untracked:

- **Git**: `git/config`, `git/ignore` · local/work: `~/.gitconfig`, `~/.gitconfig-work`
- **Zsh**: `zsh/.zshrc`, `zsh/.zprofile` · local/work: `zsh/local.zsh`
- **Fish**: `fish/config.fish` · local/work: `fish/local.fish`
- **Tmux**: `tmux/tmux.conf` (`tssh <host>` to connect, `F12` passthrough) · local: `tmux/local.conf`
- **Ghostty**: `ghostty/config` · local: `ghostty/local`
- **Vim**: `vim/vimrc` · local: `vim/local.vim`
- **Atuin**: `atuin/config.toml` (offline local history; `Ctrl+R`)
