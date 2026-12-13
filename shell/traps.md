# Zsh traps we actually hit (extracted from the bring-up transcript)

These are **real errors** from the Tab S6 setup session (Gemini export
`Gemini_Tab-S6-Linux-Setup_20261213-0133`). They are why zsh "just errored" and why the
working scripts were written in POSIX/bash. The consolidated `setup-zsh-cli.sh` fixes the
fixable ones (and patches `thefuck` for Python 3.14).

## 1. `!` in double quotes -> "event not found"
Symptom:
```text
zsh: event not found: /bin/sh
```
Cause: zsh does csh-style history expansion on `!` even inside `"..."`, e.g. `sh -c "#!/bin/sh ..."`.
Fixes:
- Use a **single-quoted** heredoc so zsh expands nothing: `adb shell << 'OUTER' ... OUTER`.
- Or `setopt nobanghist` (add to the ZDOTDIR config) to disable `!` expansion entirely.

## 2. Unquoted glob with no match aborts -> "no matches found"
Symptom:
```text
zsh: no matches found: /dev/tty.usbmodem*
zsh: no matches found: /dev/cu.usbmodem*
```
Cause: zsh errors on a non-matching glob (bash passes it through literally). This aborted multi-line pastes.
Fixes:
- `setopt nonomatch` (add to the ZDOTDIR config), or
- quote it (`ls -d '/dev/tty.usbmodem'*`), or
- use bash for the script.

## 3. Pasting placeholders / prompts literally
Symptom:
```text
zsh: no such file or directory: vm-ip-or-host
```
Cause: `<vm-ip-or-host>` (a placeholder) or a copied shell prompt got pasted verbatim.
Fix: never paste `<...>` or `user@host $` prompts; substitute real values first.

## 4. `grep` aliased to `rg` (ripgrep) changes flag semantics
Symptom: `grep -E ...` silently behaves differently / "rg alias conflict".
Cause: ripgrep uses `-e` for pattern, not `-E`; aliasing `grep=rg` breaks GNU-grep scripts.
Fix: **do not** alias `grep` to `rg`. Call `rg` directly, or `command grep` for GNU semantics.
(macOS host had `grep` aliased to `rg`, which broke `ifconfig | grep -E/-B` pipelines.)

## 5. mamba "activate" not found
Symptom: `mamba activate` errors until the hook is evaluated.
Fix: `eval "$(mamba shell hook --shell zsh)"` (or the block written by `mamba shell init`).
See `python/init-shell.sh`.

## 6. General lesson
- Interactive shell: zsh is fine **with** the options above.
- Scripts: use `#!/usr/bin/env bash` + `set -euo pipefail`. Avoid zsh-only syntax in scripts.
- Avoid `source <(...)` inside POSIX `sh`; it's fine in zsh/bash but not `dash`.

## 7. State of the real config (what shipped)
The final install uses **`~/.zshenv` -> `ZDOTDIR=~/.config/zsh`** and deletes stub `~/.zshrc`
(see `shell/setup-zsh-cli.sh`); the earlier `~/.zshrc`+mamba bootstrap is in
`shell/reference/zshrc-mamba-interim`. The installer also patches `thefuck` for Python 3.14
(`distutils.spawn.find_executable` -> `shutil.which`). The real `~/.config/zsh/.zshrc` (identical
to `shell/zdotdir/.zshrc`) keeps several mappings that classically cause these traps:
- `alias grep="rg"` (trap #4) — kept. Use `command grep` in scripts that expect GNU `grep -E`.
- `alias find="fd"`, `alias du="dust"`, `alias df="duf"` — same class; use `command <tool>` in scripts.
- No `setopt nonomatch` / `setopt nobanghist` — traps #1 and #2 are still live. Optional add-on:
  `setopt nonomatch nobanghist`.
- `battery`/`watts` lines use `\$(...)` (escaped `$`); if the value prints literally, change
  `\$(` to `$(`.
These are documented, not auto-changed, so the repo mirrors the device.
