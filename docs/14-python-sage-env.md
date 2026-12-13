# 14 — Python env: Miniforge + Sage + ROOT

Local scientific Python stack on the tablet, all from **conda-forge**, driven by **mamba**.
This is the interpreter the local AI agent uses for `run_python`, and it's where SageMath and
ROOT (CERN) live for physics work.

## 14.1 Components
| Part | What | Where |
|---|---|---|
| Miniforge | conda-forge base + `mamba` | `~/miniforge3/` |
| env `sage` | SageMath + ROOT + agent extras | `~/miniforge3/envs/sage/` |
| python | used by `qwen-agent` `run_python` | `~/miniforge3/envs/sage/bin/python` |
| shell init | mamba for bash + zsh | `~/.bashrc`, `~/.zshrc` |

## 14.2 Install
```bash
./python/install-miniforge.sh   # Miniforge3-Linux-<arch>.sh -> ~/miniforge3 (cached in python/.cache/)
./python/init-shell.sh          # mamba shell init --shell bash / --shell zsh
source ~/.zshrc                 # or ~/.bashrc
./python/create-sage-env.sh     # mamba create/install -n sage from python/envs/sage.txt
```

The package spec (`python/envs/sage.txt`):
```text
sage
root
pymupdf
python-docx
python-pptx
```

## 14.3 Verify
```bash
mamba activate sage
sage --version
python -c "import fitz, docx, pptx; print('agent extras ok')"
which python   # -> ~/miniforge3/envs/sage/bin/python
```

## 14.4 Use
```bash
mamba activate sage
sage -c 'print(factor(2024))'
root --version
# the AI agent already points here:
cd ~/AI_Workspace && qwen-agent
```

## 14.5 Why mamba / conda-forge
- conda-forge has prebuilt **aarch64** SageMath and ROOT; building either from source on-device is
  impractical.
- `mamba` resolves/installs far faster than classic conda.
- One env keeps ROOT/Sage deps isolated from the system Python and from the agent's stdlib-only code.

## 14.6 Troubleshooting
- **`mamba: command not found` after install** -> `./python/init-shell.sh` then restart the shell
  (or `source ~/.zshrc`). Confirm `echo $MAMBA_ROOT_PREFIX`.
- **Channel/priority pain** -> always pass `-c conda-forge`; don't mix `defaults`/`anaconda`.
- **Big download / slow** -> Sage+ROOT are multi-GB; run on Wi-Fi, expect a long first create.
- **ROOT not importing in a script** -> run inside the `sage` env (activate first), not system python.
- **Agent runs system python** -> check `$SAGE_ENV` (`ai/agent/qwen-agent`); default is
  `~/miniforge3/envs/sage`, set explicitly if your prefix differs.
- **Disk space** -> `mamba clean --all -y` to drop package caches; envs themselves stay.
