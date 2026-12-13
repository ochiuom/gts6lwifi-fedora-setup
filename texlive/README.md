# TeX Live (physics / quantum circuits / Beamer / reports)

Fedora build of the same package set used on NixOS (`texliveSmall.withPackages [...]`,
see `nixos-reference.nix`). Fedora has no `withPackages` builder, so the analog is a
**base scheme + collections + explicit leaf packages**, installed via dnf.

## Files
```text
texlive/
  packages-fedora.txt     # canonical, deduped package list (source of truth)
  install.sh              # sudo dnf install --skip-unavailable from that list
  verify.sh              # check binaries + compile examples/smoke-test.tex
  examples/smoke-test.tex # beamer + quantikz + circuitikz + siunitx + physics + biblatex
  examples/smoke-test.bib
  nixos-reference.nix     # original NixOS declaration (reference)
```

## Install
```bash
./texlive/install.sh        # idempotent; safe to re-run
./texlive/verify.sh
```

## Mapping notes (NixOS -> Fedora)
- `texliveSmall` + collections  ->  `texlive-scheme-small` + `texlive-collection-*` (same names).
- `latex-bin`/`latexmk`         ->  `latexmk` (standalone RPM).
- `biber`, `dvipng`             ->  standalone RPMs (not `texlive-*`).
- `revtex4-1`                   ->  `texlive-revtex4`.
- `libertinus-type1`            ->  shipped in `texlive-libertinus` (no separate RPM).
- Leaf packages already inside `collection-latexextra`/`fontrecommended` are listed anyway
  for intent; dnf satisfies them from the collection (no duplicates).
- Some names (`texlive-noto`, `texlive-amsmath`, `texlive-abstract`, ...) may not exist as
  separate RPMs on a given release; `--skip-unavailable` skips them safely.

## Reality of the actual install (this device)
Two commands were run during bring-up (an earlier leaf-only list, then the scheme+collections
list). They overlap heavily; dnf skips already-installed packages, so **no duplicate files**,
but the first list was redundant. Total installed size: **~3 GB**.

Canonical approach going forward: **run only `install.sh`** (the deduped union). Don't run two lists.

## Verify a real doc
```bash
cd texlive/examples
latexmk -lualatex -interaction=nonstopmode -halt-on-error -outdir=.build smoke-test.tex
```

## Toolchain choices
- Compile reports/Beamer with **lualatex** (fontspec/libertinus friendly) or **pdflatex** for speed.
- `latexmk -lualatex` handles the biber + rerun passes for you.
- On aarch64 all of this is native; no cross-compile needed.
