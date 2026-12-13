#!/usr/bin/env bash
# Verify TeX Live tools exist and a representative Beamer/quantikz/circuitikz doc compiles.
set -euo pipefail
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

echo "== binaries =="
for b in latexmk biber dvipng lualatex kpsewhich; do
  if command -v "$b" >/dev/null 2>&1; then echo "  ok: $b ($(command -v "$b"))"; else echo "  MISSING: $b"; fi
done

echo "== key packages present (kpsewhich) =="
for f in beamer.cls quantikz.sty circuitikz.sty siunitx.sty physics.sty mathtools.sty \
         tcolorbox.sty biblatex.sty booktabs.sty revtex4-2.cls moderncv.cls; do
  if kpsewhich "$f" >/dev/null 2>&1; then echo "  ok: $f"; else echo "  missing: $f"; fi
done

echo "== smoke test build (into examples/.build) =="
OUT="${HERE}/examples/.build"
mkdir -p "$OUT"
( cd "${HERE}/examples" && latexmk -lualatex -interaction=nonstopmode -halt-on-error \
    -outdir="$OUT" smoke-test.tex >/dev/null 2>&1 ) \
  && echo "  ok: examples/smoke-test.tex compiled -> $OUT/smoke-test.pdf" \
  || { echo "  FAILED: see $OUT"; exit 1; }
