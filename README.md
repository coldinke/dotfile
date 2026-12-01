# dotfiles (`~/.config`)

In-place XDG `~/.config` configuration for macOS & Linux.

## Quick Init 

```bash
curl -fsSL https://raw.githubusercontent.com/coldinke/dotfile/main/init.sh | bash
```
> SSH / Private repo: `curl -fsSL https://raw.githubusercontent.com/coldinke/dotfile/main/init.sh | DOTFILES_REPO=git@github.com:coldinke/dotfile.git bash`

### Choose Fish or Zsh

In a terminal, the installer prompts for `fish` or `zsh`. Press Enter to keep your current settings. For unattended runs, omit the choice to keep the current settings, or set `DOTFILES_SHELL=fish` or `DOTFILES_SHELL=zsh`. You can also pass the choice explicitly:

```bash
curl -fsSL https://raw.githubusercontent.com/coldinke/dotfile/main/init.sh | bash -s -- --shell fish
```

Install the chosen shell first. The installer runs `chsh` for the current account and may request a password. If the executable is missing from `/etc/shells`, it uses `sudo` to register it. Both sets of dotfiles stay installed. Ghostty and tmux read machine-local selections, followed by your own local overrides.

Start a new login session for the account change. Reload Ghostty and open a new terminal. For an existing tmux server, run `tmux source-file "${XDG_CONFIG_HOME:-$HOME/.config}/tmux/tmux.conf"` and open a new pane.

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
