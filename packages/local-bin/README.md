# `~/.local/bin` tools (NOT installed via dnf)

Standalone tools installed into `~/.local/bin`:
`bandwhich`, `btm` (bottom), `broot`, `carapace`, `navi`, `yazi`, `ya`
(plus our own `qwen-agent`; `mpd-mpris` optional).

## Verified method (this is how it was actually done)
The canonical installer `shell/setup-zsh-cli.sh` (step 3) downloads **prebuilt aarch64 release
assets** straight from each project's GitHub "latest" release, via a small `install_gh()` helper
that queries the API, picks the matching `arm64|aarch64` asset, extracts it, and moves the binary
into `~/.local/bin`. `broot` comes from its official download URL. `starship` and `atuin` use
their official installers.

- Why not dnf: the dnf step used `--skip-unavailable`; these aren't packaged for Fedora aarch64
  (or were skipped), so they were fetched out of band.
- Why `~/.local/bin`: it is ahead of `/usr/bin` on PATH (set in the zsh config), so these win
  over any older dnf copy.
- These are **static prebuilt binaries**, so no Rust/Go toolchain is needed on the tablet.
  `cargo`/`go` are documented as fallbacks only.

## Install
```bash
./packages/local-bin/install.sh      # standalone (matches step 3 of setup-zsh-cli.sh)
# or just run the full shell setup, which includes this:
./shell/install.sh
```

## Method per tool (verified)
| Tool | Source |
|---|---|
| broot | `https://dystroy.org/broot/download/aarch64-unknown-linux-gnu/broot` |
| carapace | GitHub release `carapace-sh/carapace-bin`, `linux_aarch64.tar.gz` |
| navi | GitHub release `denisidoro/navi`, `aarch64...linux...tar.gz` |
| yazi + ya | GitHub release `sxyazi/yazi`, `aarch64-unknown-linux-gnu.zip` |
| btm (bottom) | GitHub release `ClementTsang/bottom`, `aarch64-unknown-linux-gnu.tar.gz` |
| bandwhich | GitHub release `imsnif/bandwhich`, `aarch64-unknown-linux-gnu.tar.gz` |
| starship / atuin | official installers (`starship.rs`, `setup.atuin.sh`) — by `setup-zsh-cli.sh` |
| mpd-mpris (optional) | `GOBIN=~/.local/bin go install github.com/nfnty/mpd-mpris@latest` |
| qwen-agent | copy from `ai/agent/qwen-agent` |

## Fallbacks (only if a prebuilt asset is missing)
```bash
cargo install --locked --root ~/.local bandwhich|bottom|navi
# cargo writes to <root>/bin = ~/.local/bin (that's the trick; no sudo)
```

## Verify
```bash
for c in bandwhich btm broot carapace navi yazi ya mpd-mpris qwen-agent; do
  command -v "$c" >/dev/null && echo "ok: $c -> $(command -v "$c")" || echo "MISSING: $c"
done
```

## Notes
- `install.sh` keeps downloads under `~/.cache/local-bin/` and removes them after extraction
  (no `/tmp` scratch). The canonical `setup-zsh-cli.sh` uses `mktemp -d`; set `TMPDIR` if needed.
- `broot --install` adds the `br` shell function; the zsh config sources it from
  `~/.config/broot/launcher/bash/br`.
