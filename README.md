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

### Shared shell experience

Fish and Zsh source `shell/common` and put `shell/bin` on PATH. Define shared aliases in `shell/aliases` via `dotfiles_alias`, and tool defaults in `shell/common`. Use shell-specific files for native initialization and functions that change the current shell.

| Operation | In either shell |
|---|---|
| Prompt and navigation | Current directory on the left, Git branch on the right. Use `..`, `mkcd DIR`, or zoxide's `z`. |
| Search | Ctrl+R searches Atuin history. With fzf, Ctrl+T inserts files and Alt+C changes directory. `fe` opens a file and `fco` switches branches. |
| Files | `ll` shows visible entries in long format. `la` includes hidden entries, excluding `.` and `..`. `lt` shows a two-level tree. |
| Git | `gl` pulls. `gp` pushes the current branch to the same name on the selected remote. `gd` shows changes and `glog` shows history. |
| Local requests | `lcurl URL` bypasses the proxy for localhost, 127.0.0.1, and ::1. |
| Remote sessions | `tssh HOST [SESSION]` attaches to tmux. `EDITOR` is vim locally and nvim over SSH when available. |
| Proxy | `proxy on PORT [SOCKS_PORT]`, `proxy off`, `proxy help`. The default SOCKS5 port is HTTP port + 1. |
| Development tools | Both configure Homebrew, Go, Cargo, OrbStack, Android, pnpm, pyenv and Homebrew Miniconda when available. |

Install the same optional tools on each machine for matching capabilities. Without Atuin, Ctrl+R uses fzf if available. The shells retain their own syntax, completions and plugin systems. SDKMAN's native `sdk` function is loaded by Zsh. Machine-local overrides load last and can customize these defaults.

`gl` runs `git pull` and accepts options such as `--rebase`. `gp` runs
`git -c push.default=current -c push.autoSetupRemote=true push`, using Git's
configured push remote (usually origin) and establishing tracking on first push.
`gp origin` selects origin explicitly. Explicit push refspecs in arguments or
remote configuration take precedence. Use `git commit`, `git branch`, `git switch`,
and `pyenv` directly.

`cat FILE`, `du DIR`, and `df .` use bat, dust, and duf for terminal views.
Options, redirected output, or missing viewers select the system command.
`cat` also uses the system command for piped or redirected input. Call the
viewer directly for its own options. `gd` preserves Git's patch format and exit status.

### Verify a machine

Run `python3 -m unittest discover -s tests -p 'shell_*.py' -v` from the checkout. The suite starts real Fish and Zsh processes with temporary homes. The command tests substitute Git, SSH, fzf selection and the editor to check arguments without connecting to a host. The key-binding test uses installed fzf and Atuin. The terminal test sends actual keystrokes to each shell through a private tmux socket and checks the chosen file, directory and history entry. A skipped test means that capability still needs verification on that machine.

For terminal acceptance, open a fresh pane in each shell. Check Ctrl+R with an existing history entry, insert a filename containing a space with Ctrl+T, change directories with Alt+C, and compare the prompt in the same Git checkout. Repeat on each target OS with the same tools and check local overrides if results differ.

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
