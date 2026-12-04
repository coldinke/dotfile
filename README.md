# dotfiles (`~/.config`)

In-place XDG `~/.config` configuration for macOS & Linux.

## Quick Init

```bash
curl -fsSL https://raw.githubusercontent.com/coldinke/dotfile/main/init.sh | bash
curl -fsSL https://raw.githubusercontent.com/coldinke/dotfile/main/init.sh | bash -s -- --shell fish   # or zsh
```
> SSH: `curl -fsSL https://raw.githubusercontent.com/coldinke/dotfile/main/init.sh | DOTFILES_REPO=git@github.com:coldinke/dotfile.git bash`

## Sync & Verify

```bash
git -C ~/.config pull --rebase
git -C ~/.config status
python3 -m unittest discover -s ~/.config/tests -p 'shell_*.py' -v
```

## Layout

Deny-by-default `.gitignore` (`/*`); only whitelisted paths are tracked:

- **Shared (`shell/`)**: `common` (env, PATH), `aliases`, `proxy`, `bin/{dotfiles-view,fe,fco,gd,tssh}`
- **Fish**: `fish/config.fish`, `fish/conf.d/{20,30,35,40}-*.fish`, `fish/fish_plugins` · private: `fish/conf.d/50-*.fish`
- **Zsh**: `zsh/.zshrc`, `zsh/.zprofile`, `zsh/conf.d/{20,30,35,40}-*.zsh` · private: `zsh/conf.d/50-*.zsh`
- **Terminals & Multiplexer**: `ghostty/config`, `kitty/kitty.conf`, `tmux/tmux.conf`
- **CLI & Editor**: `git/{config,ignore}`, `vim/vimrc`, `bat/config`, `atuin/config.toml`

## Shell shortcuts

<details>
<summary>Files, navigation, and tools</summary>

| Task | Shortcuts |
|---|---|
| List files | `ls` lists visible entries. `ll` shows them in long format. `la` adds hidden entries, excluding `.` and `..`. All three use eza when available and otherwise use system ls. `lt` shows a two-level tree with eza or tree. |
| Read a file | `cat FILE` uses bat for syntax highlighting without a pager. |
| Check disk usage | `du DIR` uses dust for directory sizes. `df .` uses duf for filesystem space. |
| Navigate | `..` runs `cd ..`. |
| Local requests | `lcurl URL` bypasses the proxy for localhost, 127.0.0.1, and ::1. Example `lcurl http://127.0.0.1:3000/`. |

Use `pyenv` directly for Python version management.

For `cat`, `du`, and `df`, options, piped or redirected output, and missing
viewers select the system command. Examples include `cat -n FILE`, `du -sh DIR`,
and `df -h .`. Invoke the viewer directly for its own options.

</details>

<details>
<summary>Git shortcuts</summary>

| Task | Shortcut | Command and behavior |
|---|---|---|
| Inspect changes | `gd` | `git diff` shows unstaged changes. `gd --staged` shows staged changes. |
| Inspect history | `glog` | `git log` with a graph and formatted commit details. `glog -5` limits it to five commits. |
| Pull | `gl` | `git pull` fetches and integrates the current branch's upstream. Extra arguments work as usual, e.g. `gl --rebase`. |
| Push | `gp` | Push the current branch to the same name on Git's selected remote, and establish tracking on the first push. `gp origin` selects origin explicitly. |
| Pick a branch | `fco` | fzf selects a local branch to switch to, or a remote branch to create a local tracking branch. |

Definitions live in `shell/aliases`. `gd` and `fco` are executable scripts in
`shell/bin/`.

`gp` runs `git -c push.default=current -c push.autoSetupRemote=true push`.
Remote selection follows Git's branch and repository settings, usually origin.
Explicit push refspecs in arguments or remote configuration take precedence.
Use `git commit`, `git branch`, and `git switch` for commits and branch management.

</details>

<details>
<summary>Other standalone commands</summary>

| Command | Use |
|---|---|
| `fe` | Pick a file with fzf and open it with `$EDITOR` (default vim). Escape cancels selection. |
| `tssh HOST [SESSION]` | Create or attach to a remote tmux session over SSH. The default session is `main`, e.g. `tssh dev` or `tssh dev project`. |

</details>
