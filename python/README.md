# Python / Miniforge + Sage + ROOT (conda-forge)

Local scientific Python on the tablet: **Miniforge** (conda-forge default channel), a **`sage`**
environment with **SageMath** and **ROOT (CERN)**, plus the extras the local `qwen-agent`
needs (`pymupdf`, `python-docx`, `python-pptx`).

Matches what was done by hand on the device (Miniforge aarch64 -> `mamba shell init` for
bash+zsh -> `mamba create -n sage sage` -> `mamba install root`).

## Files
```text
python/
  install-miniforge.sh     # download (into repo .cache/, not /tmp) + silent install to ~/miniforge3
  init-shell.sh            # mamba shell init for bash AND zsh
  create-sage-env.sh       # create/update envs/sage.txt into env 'sage'; print versions
  envs/sage.txt            # package spec (source of truth)
```

## Install (order matters)
```bash
./python/install-miniforge.sh
./python/init-shell.sh
source ~/.zshrc          # or ~/.bashrc
./python/create-sage-env.sh
```

Then:
```bash
mamba activate sage
sage --version
```

## Notes
- **No `/tmp`:** the installer is kept in `python/.cache/` (gitignored) and removed after install,
  per workspace rules. (The original one-liner used `/tmp`.)
- **aarch64:** uses `Miniforge3-Linux-aarch64.sh` (auto-detected from `uname -m`). Linux only.
- **`mamba shell init`** replaces the older `mamba init` alias; it wires both bash and zsh.
- **Sage is big** — expect a multi-GB env; `root` adds more. Create once, then `install` to update.
- **Cross-link:** `ai/agent/qwen-agent` runs Python via `$SAGE_ENV` (default
  `~/miniforge3/envs/sage`), so this env is what powers the agent's `run_python`/PDF/PPTX tools.
- To use a different prefix: `MINIFORGE_PREFIX=/opt/miniforge ./python/install-miniforge.sh`
  and export `MAMBA_ROOT_PREFIX` to match before the other scripts.

## Original manual commands (for reference / history)
```bash
curl -L -o /tmp/Miniforge3-Linux-aarch64.sh \
  "https://github.com/conda-forge/miniforge/releases/latest/download/Miniforge3-Linux-aarch64.sh"
bash /tmp/Miniforge3-Linux-aarch64.sh -b -p /home/tabs6/miniforge3
/home/tabs6/miniforge3/bin/mamba init bash
export MAMBA_ROOT_PREFIX=/home/tabs6/miniforge3
mamba shell init --shell zsh --root-prefix=/home/tabs6/miniforge3
mamba create -y -n sage -c conda-forge sage
eval "$($HOME/miniforge3/bin/mamba shell hook --shell zsh)"
mamba activate sage && sage --version
mamba install -c conda-forge root
```
