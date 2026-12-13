# 13 — TeX Live (physics, quantum circuits, Beamer, reports)

Reproduces the NixOS `texliveSmall.withPackages [...]` set on Fedora 44 `aarch64`. Fedora
splits TeX Live into one RPM per CTAN package, so the equivalent of `withPackages` is:
**base scheme + collections + explicit leaves**, installed with dnf.

## 13.1 Install
```bash
./texlive/install.sh      # reads texlive/packages-fedora.txt, dnf --skip-unavailable
./texlive/verify.sh       # binaries + kpsewhich + compile examples/smoke-test.tex
```

`texlive/packages-fedora.txt` is the source of truth. Edit it, re-run `install.sh` (idempotent).

## 13.2 Name mapping (NixOS -> Fedora)
| NixOS | Fedora |
|---|---|
| `texliveSmall` + `collection-*` | `texlive-scheme-small` + `texlive-collection-*` |
| `latex-bin`, `latexmk` | `latexmk` (standalone) |
| `biber`, `dvipng` | `biber`, `dvipng` (standalone) |
| `revtex4-1` | `texlive-revtex4` |
| `libertinus-type1` | inside `texlive-libertinus` |
| leaf packages | `texlive-<pkg>` (many already inside collections) |

## 13.3 What actually happened on this device
During bring-up **two** `dnf install` commands were run: a leaf-only list, then the
scheme+collections list. They overlap heavily. dnf is idempotent, so nothing was installed
twice on disk — but the first list was redundant and cost time. **~3 GB installed.**

Going forward: run only `texlive/install.sh`. Never queue two overlapping lists.

## 13.4 Build
```bash
# Beamer/reports (fontspec/libertinus):
latexmk -lualatex -interaction=nonstopmode -halt-on-error report.tex
# classic/faster:
latexmk -pdf report.tex
```

## 13.5 Smoke test
`texlive/examples/smoke-test.tex` exercises beamer, quantikz, circuitikz, siunitx, physics,
mathtools, tcolorbox, booktabs/multirow, and biblatex+biber. `verify.sh` builds it into
`examples/.build/`.

## 13.6 Troubleshooting
- **`! LaTeX Error: File 'X.sty' not found`** -> `dnf search texlive-<x>` / `tlmgr`-free install
  the RPM, or confirm it's inside a collection you already have.
- **Missing font map / mktexlsr** -> `sudo mktexlsr` and `sudo updmap-sys` once after installs.
- **biber version mismatch** -> ensure `biber` RPM matches your `texlive-biblatex`; dnf keeps them in sync.
- **Do not mix `tlmgr` (install-tl under /usr/local/texlive) with `texlive-*` RPMs** — pick RPM-managed
  TeX Live; that's the clean Fedora contract.
