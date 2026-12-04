# AGENTS.md — Repository Rules for `~/.config`

This repository manages `$HOME/.config` **in-place** on live macOS and Linux machines. Every edit directly affects the host's active shells, terminals, editor, multiplexer, and Git workflow.

All changes—across configuration files, scripts, tests, and `README.md`—must uphold three core engineering invariants: **Reviewable**, **Observable**, and **Traceable**.

---

## 1. Architecture, Precedence & Sync Strategy

Configuration follows a four-layer precedence model (from lowest to highest priority) with explicit rules for **what syncs and how**. Never introduce opaque `local.*` catch-all files (`local.fish`, `local.conf`, `ghostty/local`, `local.vim`); classify every setting by purpose:

```text
Layer 1: Shared Portable Core      shell/common, shell/aliases, shell/proxy, shell/bin/* [Public Git]
   ↓
Layer 2: Native Tool Configs       fish/*, zsh/*, tmux/*, ghostty/*, kitty/*, vim/* ...  [Public Git]
   ↓
Layer 3: Generated Host State      tmux/selected-shell.conf, ghostty/selected-shell      [Untracked Runtime]
   ↓
Layer 4: Private Overlay & Secrets conf.d/50-*.{fish,zsh}, ~/.gitconfig, 1Password (op)  [Private Sync / Vault]
```

### Sync Classification Matrix

| Category | Sync? | Mechanism & Location | Rationale |
|---|---|---|---|
| **Cross-platform / host adaptation** (OS, arch, `$SSH_CONNECTION`, optional CLIs) | **Yes — Public Git** | Guarded blocks in `shell/common` or Layer 2 configs (`uname`, `command -v`) | Keeps machine differences reviewable and traceable in one repo. |
| **Native tool defaults & UX** (aliases, bindings, themes, plugin manifests) | **Yes — Public Git** | Layer 1 (`shell/`) + Layer 2 (`fish/`, `zsh/`, `tmux/`, `ghostty/`, `kitty/`, `vim/`, `git/`, `bat/`, `atuin/`) | Single portable baseline across machines; preserve native shell idioms. |
| **Work / domain workflows** (company internal aliases, fuzzing helpers, work Git identity) | **Yes — Private Overlay** | Named drop-in modules (`fish/conf.d/50-<topic>.fish`, `fish/functions/<fn>.fish`, `zsh/conf.d/50-<topic>.zsh`, `~/.gitconfig` `[includeIf]`) | Synced via a separate private repo/overlay without leaking internal context to public Git. |
| **Secrets & credentials** (API keys, tokens, private endpoints) | **Vault Only (Never Git)** | Injected on demand via secret managers (`1Password CLI` `op`, OS Keychain) | Eliminates plaintext credentials in shell startup files. |
| **Generated selections & runtime state** (`selected-shell*`, plugin trees, history, caches) | **No — Host Generated** | Written atomically by `init.sh` or plugin managers (Fisher, TPM, optional Zsh plugins) | Deterministically reproducible per host; never hand-edited or committed. |

> **Transitional note**: `zsh/.zshrc` retains a temporary fallback for `zsh/local.zsh` only until existing host content is migrated into `zsh/conf.d/*.zsh` or `op`. Do not add new `local.*` hooks anywhere.

---

## 2. Core Invariants

### A. Reviewable
- **Small, scoped diffs**: Keep changes minimal and single-purpose. Avoid drive-by refactors, reformatting unrelated blocks, or bundling behavioral changes with style edits.
- **Readable scripts**: Write `init.sh`, `shell/*`, and `tests/*` in clear, explicit code. Prefer straightforward control flow over clever one-liners or implicit side effects so every line is easy to audit in `git diff`.
- **Concise, structural `README.md`**: Treat `README.md` as an architectural map and operator runbook—not a changelog or prose dump. Update it in lockstep when workflows, flags, or extension boundaries change, keeping tables and sections scannable.
- **Explicit `.gitignore` whitelist**: `.gitignore` uses a deny-by-default (`/*`) policy. Every newly tracked file requires a deliberate `!path` whitelist entry; never use `git add -f` to bypass ignore rules.
- **Preserve user UX & shell boundaries**: Do not alter prompts, themes, color palettes, fonts, or keybindings unless explicitly requested. Never flatten native Fish/Zsh ecosystems or degrade production configs to simplify test assertions—inject test-only overrides via temporary `conf.d/99-test.*` drop-ins inside test fixtures.

### B. Observable
- **Distinguish tracked repo vs. live host state**: Because `.gitignore` hides untracked paths, `git ls-files` only shows the public baseline—not installed plugins (Fisher/Pure, Zsh plugins, TPM) or private `conf.d/` overlay modules on disk. Inspect live directories (without reading secret values) before assuming a feature or prompt is unconfigured.
- **Explicit script diagnostics**: Scripts (`init.sh`, `shell/*`) must fail fast (`set -euo pipefail` where applicable), validate inputs, emit clear prefixed messages (e.g., `[dotfiles] ...`), and return deterministic exit codes. Only silence stderr (`2>/dev/null`) on intentional capability probes.
- **Hermetic, non-destructive verification**: Run tests inside temporary `HOME` / `XDG_CONFIG_HOME` directories and private tmux sockets (`tmux -S`):
  ```bash
  python3 -m unittest discover -s tests -p 'shell_*.py' -v
  ```
  Tests must report skipped optional dependencies explicitly and must never run `chsh`, touch `~/.zshenv`, kill the user's live tmux server, or pollute shell/Atuin history.

### C. Traceable & Reversible
- **Single source of truth per setting**: Place each configuration in exactly one layer so `git grep` immediately reveals where an alias, `PATH` entry, env var, or keybinding comes from. Avoid shadowing autoloaded plugin functions (such as defining `fish_prompt` inline in `fish/config.fish` when Fisher manages `fish/functions/fish_prompt.fish`).
- **Unified alias semantics**: Define all shared aliases exclusively in `shell/aliases` via `dotfiles_alias` (restricted to simple command prefixes so arguments append identically in Fish and Zsh). Standalone or multi-step commands (`dotfiles-view`, `gd`, `fe`, `fco`, `tssh`) must live in `shell/bin/` rather than aliases, and shell-specific files (`fish/*`, `zsh/*`) must never define divergent aliases.
- **Semantic module naming**: Name drop-in extensions by capability and load order (e.g., `35-shared.fish`, `50-company.fish`) rather than generic `local` or `misc` filenames so behavior is self-documenting.
- **Reversible host mutations**: Any bootstrap or migration logic in `init.sh` that touches pre-existing host files must archive originals into a timestamped backup directory (`.backup-YYYYMMDD-HHMMSS/`) and write generated files via atomic temp-file `mv`.
- **Untouched private & secret files**: Never modify, delete, read secrets from, or stage untracked private modules (`50-*`, transitional `zsh/local.zsh`), credentials, SSH/GPG state, or `fish_variables`. Leave `git status` clean of temporary artifacts after verification.
- **Atomic commit history**: Use Conventional Commits (`feat(scope): ...`, `fix(scope): ...`, `docs: ...`) scoped to a single concern so any change can be inspected with `git blame` and reverted cleanly with `git revert`.
