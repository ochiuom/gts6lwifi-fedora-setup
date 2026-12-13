# 2026-12-13 — Python / Miniforge + Sage + ROOT

- Installed Miniforge (conda-forge, aarch64) to ~/miniforge3; wired mamba into bash + zsh.
- Created `sage` env from conda-forge with SageMath and ROOT (CERN).
- Added agent extras to the env: pymupdf, python-docx, python-pptx (used by qwen-agent
  read_doc / extract_pdf_figures / pptx builds).
- Repo module `python/`: install-miniforge.sh (caches into python/.cache, not /tmp),
  init-shell.sh (bash+zsh), create-sage-env.sh (idempotent), envs/sage.txt; doc docs/14.
- Cross-links with ai/ (SAGE_ENV default = ~/miniforge3/envs/sage).
