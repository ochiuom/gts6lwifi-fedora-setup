# 12 — Local AI stack on-device (llama.cpp + qwen-agent)

Goal: run a small, fully offline model + a tool-using CLI agent on the tablet, supervised by
systemd, with no cloud calls. Verified on Fedora 44 `aarch64` (Snapdragon 855 / SM8150).

## 12.1 Components
| Part | What | Where |
|---|---|---|
| Server | `llama-server` (`llama-cpp-0:b6153-*.aarch64`) on `127.0.0.1:11434` | distro pkg |
| Model | Qwen2.5-1.5B-Instruct Q4_K_M (~1 GB) | `/var/lib/llama-models/` |
| Profiles | one `.env` per model | `~/llama-qwen/models.d/` |
| Launcher | loads profile, execs server | `~/llama-qwen/llama-server-run.sh` |
| Wrapper | `qwen2.5-1.5b` convenience | `~/llama-qwen/llama-qwen-server.sh` |
| Agent | stdlib Python CLI, local-API tools | `~/.local/bin/qwen-agent` |
| Math/Python | run in `sage` conda env | `~/miniforge3/envs/sage` |
| Supervision | systemd **user** unit | `~/.config/systemd/user/llama-qwen.service` |

## 12.2 Install
```bash
sudo dnf install -y llama-cpp
sudo install -d -m 0755 /var/lib/llama-models
# download Qwen2.5-1.5B-Instruct Q4_K_M, verify sha256, then:
#   sudo install -m 0644 qwen2.5-1.5b-instruct-q4_k_m.gguf \
#        /var/lib/llama-models/Qwen2.5-1.5B-Instruct-Q4_K_M.gguf
./scripts/setup-ai-stack.sh
systemctl --user daemon-reload
systemctl --user enable --now llama-qwen.service
```

## 12.3 Verify
```bash
systemctl --user status llama-qwen.service
curl -s http://127.0.0.1:11434/v1/models
```

## 12.4 Daily use
```bash
cd ~/AI_Workspace && qwen-agent
```
The agent keeps a running `worklog.md` in its workspace, can read PDF/DOCX/PPTX, write files,
extract PDF figures, and run Python in the `sage` env.

## 12.5 Key parameters (why these values)
- `-np 1` single slot; tiny model + limited RAM (parallel slots bloat KV cache).
- `-c ${CTX_SIZE:-4096}` modest context; raise only if RAM allows.
- `-b 1024 -ub 512`, `-tb $BATCH_THREADS` tuned for the SoC.
- `--jinja` so chat templates/tool calling work.
- **Do not** add `--flash-attn on` or `--cache-type-v q8_0` on `b6153` here — they error.

## 12.6 Add another model (modular)
```bash
cat > ~/llama-qwen/models.d/llama3.2-1b.env <<'ENV'
MODEL_DIR="${MODEL_DIR:-/var/lib/llama-models}"
MODEL_FILE="${MODEL_FILE:-Llama-3.2-1B-Instruct-Q4_K_M.gguf}"
HOST="${HOST:-127.0.0.1}"; PORT="${PORT:-11434}"
CTX_SIZE="${CTX_SIZE:-4096}"; THREADS="${THREADS:-6}"; BATCH_THREADS="${BATCH_THREADS:-6}"
ENV
~/llama-qwen/llama-server-run.sh llama3.2-1b
AI_MODULE=llama3.2-1b systemctl --user restart llama-qwen.service
```

## 12.7 Troubleshooting
- **Server won't start:** `journalctl --user -u llama-qwen -b`; check model path/perms.
- **HTTP 400 from agent:** context overflow — it auto-compacts and retries once; lower `CTX_SIZE` or shorter docs.
- **`run_python` uses wrong python:** set `SAGE_ENV=/path/to/env`.
- **Slow/oom:** drop `CTX_SIZE`/threads; keep `MemoryMax` in the unit.
- **Agent asks you to run commands:** system prompt forbids it; if it still does, the profile/model may be ignoring tools — use a tool-capable instruct model.
