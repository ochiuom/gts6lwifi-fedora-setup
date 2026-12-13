# 17 — `~/.local/bin` tools (why not dnf, and how we installed them)

A handful of modern CLI tools live in `~/.local/bin`, not `/usr/bin`: `bandwhich`, `btm`
(bottom), `broot`, `carapace`, `navi`, `yazi`, `ya` (plus our `qwen-agent`; `mpd-mpris`
optional).

## 17.1 Verified method
The canonical installer `shell/setup-zsh-cli.sh` (step 3) downloads **prebuilt aarch64 release
binaries** from each project's GitHub "latest" release using an `install_gh()` helper (GitHub API
-> pick `arm64|aarch64` asset -> extract -> move binary into `~/.local/bin`). `broot` is fetched
from its official download URL; `starship`/`atuin` use their official installers.

- The dnf installer used `--skip-unavailable`; these aren't packaged for Fedora aarch64 (or were
  skipped), so they were fetched out of band.
- `~/.local/bin` is ahead of `/usr/bin` on PATH (set in `~/.config/zsh/.zshrc`), so these take
  precedence.
- They are static prebuilt binaries — **no Rust/Go toolchain needed** on the tablet. `cargo`/`go`
  are fallbacks only.

## 17.2 Install
```bash
./packages/local-bin/install.sh      # standalone (mirrors step 3 of setup-zsh-cli.sh)
# or run the whole shell setup:
./shell/install.sh
```

Per-tool sources are in `packages/local-bin/README.md`:

| Tool | Source |
|---|---|
| broot | `dystroy.org/broot/download/aarch64-unknown-linux-gnu/broot` |
| carapace | release `carapace-sh/carapace-bin` (`linux_aarch64.tar.gz`) |
| navi | release `denisidoro/navi` (`aarch64...linux...tar.gz`) |
| yazi + ya | release `sxyazi/yazi` (`aarch64-unknown-linux-gnu.zip`) |
| btm (bottom) | release `ClementTsang/bottom` (`aarch64-unknown-linux-gnu.tar.gz`) |
| bandwhich | release `imsnif/bandwhich` (`aarch64-unknown-linux-gnu.tar.gz`) |
| starship / atuin | official installers, run by `setup-zsh-cli.sh` |
| mpd-mpris (optional) | `GOBIN=~/.local/bin go install github.com/nfnty/mpd-mpris@latest` |
| qwen-agent | copy from `ai/agent/qwen-agent` |

## 17.3 Verify
```bash
for c in bandwhich btm broot carapace navi yazi ya mpd-mpris qwen-agent; do
  command -v "$c" >/dev/null && echo "ok: $c -> $(command -v "$c")" || echo "MISSING: $c"
done
```

## 17.4 Notes
- Fallback only (if a prebuilt asset is missing): `cargo install --locked --root ~/.local
  bandwhich|bottom|navi` — cargo writes to `<root>/bin` = `~/.local/bin`, no sudo.
- `install.sh` keeps downloads under `~/.cache/local-bin/` and removes them after extraction
  (no `/tmp` scratch). `setup-zsh-cli.sh` uses `mktemp -d`; set `TMPDIR` if desired.
- The zsh config aliases many of these (`grep=rg`, `find=fd`, `du=dust`, `df=duf`, `br=broot`,
  `nav=navi`, `lg=lazygit`, `top=btop`) and hooks `starship/atuin/thefuck/carapace/zoxide/fzf`;
  missing binaries are guarded with `command -v`, so startup won't break.
