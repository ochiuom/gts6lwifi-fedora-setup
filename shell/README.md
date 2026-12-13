# Shell (zsh) setup + the traps we hit

This is your **actual** zsh setup plus the lessons from the bring-up. The single source of truth
is `setup-zsh-cli.sh` — the consolidated, idempotent installer (exactly how it was done from the
chat thread). It runs in `bash`, so interactive zsh aliases/comments never interfere.

## Files
```text
shell/
  setup-zsh-cli.sh   # CANONICAL: dnf + starship/atuin + prebuilt aarch64 bins + configs + usermod
  install.sh         # thin wrapper -> execs setup-zsh-cli.sh
  zshenv             -> ~/.zshenv                 (export ZDOTDIR="$HOME/.config/zsh")
  zdotdir/.zshrc     -> ~/.config/zsh/.zshrc      (real config; identical to what the script writes)
  starship.toml      -> ~/.config/starship.toml
  atuin/config.toml  -> ~/.config/atuin/config.toml
  reference/zshrc-mamba-interim  # earlier ~/.zshrc (ZDOTDIR + mamba); superseded by ~/.zshenv
  traps.md           # the actual zsh errors from the session + fixes
```

The layout is **ZDOTDIR-via-`~/.zshenv`**: `~/.zshenv` sets `ZDOTDIR=~/.config/zsh`; zsh reads
`$ZDOTDIR/.zshrc`. The installer removes stub `~/.zshrc ~/.zprofile ~/.zlogin ~/.zlogout`. It
does **not** add a mamba hook — add to the ZDOTDIR config if you use conda/mamba:
`export MAMBA_EXE="$HOME/miniforge3/bin/mamba"`,
`export MAMBA_ROOT_PREFIX="$HOME/miniforge3"`, then
`eval "$("$MAMBA_EXE" shell hook --shell zsh --root-prefix "$MAMBA_ROOT_PREFIX")"`.
See `docs/16`.

## Apply
```bash
./shell/install.sh          # wrapper (same as: bash shell/setup-zsh-cli.sh)
```
It then does six steps: dnf packages (`--skip-unavailable`), Starship+Atuin installers, prebuilt
aarch64 GitHub-release binaries (`carapace navi yazi ya btm bandwhich`, plus `broot` from its
download URL) into `~/.local/bin`, ZDOTDIR cleanup + `~/.zshenv`, write
`starship.toml`/`atuin/config.toml`/`~/.config/zsh/.zshrc`, then `sudo usermod -s /usr/bin/zsh`
and print `[OK]/[MISS]` per binary. thefuck is patched for Python 3.14
(`distutils.spawn.find_executable` → `shutil.which`).

Reload with `exec zsh -l`.

## What's in the real config
- Env: PATH (`.local/bin`, `.cargo/bin`), EDITOR/VISUAL=nvim, LESS, FZF opts, Qt platform.
- `setopt INTERACTIVE_COMMENTS`; XDG history, 50k, `EXTENDED_HISTORY`, `HIST_IGNORE_*`, `SHARE_HISTORY`.
- Completion + keybindings; plugin sourcing (Fedora paths) for autosuggestions + syntax-highlighting.
- Aliases: navigation, eza listings, `cat=bat`, `grep=rg`, `find=fd`, `du=dust`, `df=duf`,
  git/tmux, tablet diagnostics (battery/watts via upower), gocryptfs vault aliases.
- Helpers/widgets: `usage`, `clean-all`, `UP` (system upgrade dashboard), `syncto` (rsync UI),
  fzf cd widget, zoxide `zi` widget, `fif`, `glog`.
- Tool hooks: fzf, zoxide, starship, atuin (`--disable-up-arrow`), thefuck (`--alias`),
  carapace, broot.

## Traps that remain (read `traps.md`)
The real config intentionally keeps some mappings that *were* the source of trouble:
- `alias grep="rg"` — ripgrep uses `-e` not `-E`; it broke `grep -E` pipelines on the macOS host.
  On Fedora it's usually fine, but use `command grep` when a script expects GNU grep.
- `alias find="fd"`, `du="dust"`, `df="duf"` — scripts expecting GNU flags must call `command find`
  / `/bin/df`.
- It does **not** set `nonomatch` / `nobanghist`, so the classic zsh traps (unmatched globs, `!`
  history expansion) are still live. Add them if they bite you:
  ```zsh
  setopt nonomatch nobanghist
  ```
- `battery`/`watts` aliases use `\$(...)` (escaped `$`); if they print literally, change `\$(` to `$(`.

## Extra tools
Everything the aliases/hooks need is installed by `setup-zsh-cli.sh` (dnf + prebuilt releases).
See `packages/local-bin/` and `docs/17-local-bin-tools.md` for the verified downloader details.
