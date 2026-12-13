#!/usr/bin/env bash
# Install the "modern CLI" tools that live in ~/.local/bin, NOT via dnf.
# Verified method (same as shell/setup-zsh-cli.sh): download PREBUILT aarch64 release
# assets from GitHub (+ broot from its official URL) and drop binaries into ~/.local/bin.
# cargo/go are kept only as fallbacks. Temp stays under ~/.cache (no /tmp scratch).
set -euo pipefail
BIN="$HOME/.local/bin"
CACHE="${XDG_CACHE_HOME:-$HOME/.cache}/local-bin"
mkdir -p "$BIN" "$CACHE"
have() { command -v "$1" >/dev/null 2>&1; }

install_gh() { # repo asset-regex bin...
  local repo="$1" pattern="$2"; shift 2
  local url tmp bin existing
  url=$(curl -fsSL "https://api.github.com/repos/$repo/releases/latest" | python3 -c "
import sys, json, re
data = json.load(sys.stdin)
for a in data.get('assets', []):
    u = a['browser_download_url']
    if re.search(r'$pattern', u, re.I) and not re.search(r'\.(sha256|sig|pem|sbom|txt|json|deb|rpm)$', u, re.I):
        print(u); break
" 2>/dev/null || true)
  if [[ -z "${url:-}" ]]; then
    echo "Warning: no matching aarch64 asset for $repo (skipped)" >&2
    return 1
  fi
  echo "  -> $repo: $(basename "$url")"
  tmp=$(mktemp -d "$CACHE/dl.XXXXXX")
  curl -fL "$url" -o "$tmp/pkg"
  if [[ "$url" == *.zip ]]; then unzip -qo "$tmp/pkg" -d "$tmp"; else tar -xf "$tmp/pkg" -C "$tmp"; fi
  for bin in "$@"; do
    existing=$(find "$tmp" -type f -name "$bin" | head -n1)
    if [[ -n "$existing" ]]; then
      install -m 0755 "$existing" "$BIN/$bin"
    else
      echo "  !! $bin not found inside $repo archive" >&2
    fi
  done
  rm -rf "$tmp"
}

echo "== prebuilt aarch64 releases -> $BIN =="
if ! have broot; then
  curl -fL "https://dystroy.org/broot/download/aarch64-unknown-linux-gnu/broot" -o "$BIN/broot"
  chmod +x "$BIN/broot" && broot --install >/dev/null 2>&1 || true
fi
install_gh "carapace-sh/carapace-bin" "linux_(arm64|aarch64)\.tar\.gz$" carapace || true
install_gh "denisidoro/navi"          "(aarch64|arm64).*linux.*\.tar\.gz$" navi || true
install_gh "sxyazi/yazi"              "aarch64-unknown-linux-gnu\.zip$" yazi ya || true
install_gh "ClementTsang/bottom"      "aarch64-unknown-linux-gnu\.tar\.gz$" btm || true
install_gh "imsnif/bandwhich"         "aarch64-unknown-linux-gnu\.tar\.gz$" bandwhich || true

# Optional: mpd-mpris (Go; not part of setup-zsh-cli.sh). Usually not needed.
if ! have mpd-mpris && have go; then
  GOBIN="$BIN" go install github.com/nfnty/mpd-mpris@latest \
    || echo "mpd-mpris: check module path / use a release" >&2
fi

# Fallbacks only if a prebuilt download failed and cargo/go exist.
if ! have bandwhich && have cargo; then cargo install --locked --root "$HOME/.local" bandwhich || true; fi
if ! have btm       && have cargo; then cargo install --locked --root "$HOME/.local" bottom    || true; fi
if ! have navi      && have cargo; then cargo install --locked --root "$HOME/.local" navi      || true; fi

echo "== $BIN =="
ls -la "$BIN"
echo
for c in bandwhich btm broot carapace navi yazi ya; do
  if have "$c"; then echo "ok: $c -> $(command -v "$c")"; else echo "MISSING: $c"; fi
done
