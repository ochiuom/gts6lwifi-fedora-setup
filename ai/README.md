# Local AI stack (llama.cpp + qwen-agent)

Runs a small local model (Qwen2.5-1.5B-Instruct Q4_K_M, ~1 GB) fully offline on the
tablet with `llama-server` (OpenAI-compatible API) and a small CLI workspace agent.
Tuned for Fedora 44 `aarch64` (Snapdragon 855 / SM8150).

## Design (modern, modular)
- **Server:** `llama-server` from the distro `llama-cpp` package (verified `b6153`), bound to
  `127.0.0.1:11434`, OpenAI-compatible `/v1`.
- **Model profiles:** one `.env` per model in `llama-qwen/models.d/`; the launcher sources it.
  Add a model = drop in a new `.env`, no script edits.
- **Agent:** `qwen-agent` (Python, stdlib only) calls the local API with tools
  (`list_files`, `read_doc`, `write_file`, `run_python`, `extract_pdf_figures`) scoped to a
  workspace dir; math/Python runs in the `sage` conda env.
- **Supervision:** systemd **user** service (`ai/systemd/llama-qwen.service`) — starts at login,
  restarts on failure.
- **No secrets, no personal paths committed:** everything resolves from `$HOME`/env with
  overrides (`AI_HOME`, `MODEL_DIR`, `SAGE_ENV`, `LLAMA_URL`).

## Layout
```text
ai/
  llama-qwen/
    models.d/qwen2.5-1.5b.env     # model profile (paths, port, ctx, threads)
    llama-server-run.sh           # generic launcher: loads a profile, execs llama-server
    llama-qwen-server.sh          # wrapper: profile=qwen2.5-1.5b
  agent/qwen-agent                # Python CLI agent (stdlib + optional pymupdf/python-docx/pptx)
  systemd/llama-qwen.service      # systemd --user unit
  workspace/                      # default agent workspace (worklog.md lives here)
```

## Install (on the tablet)
```bash
# 1. server from distro
sudo dnf install -y llama-cpp   # provides llama-server

# 2. model
sudo install -d -m 0755 /var/lib/llama-models
# download Qwen2.5-1.5B-Instruct Q4_K_M (~1 GB) and verify checksum, then:
#   sudo mv qwen2.5-1.5b-instruct-q4_k_m.gguf /var/lib/llama-models/Qwen2.5-1.5B-Instruct-Q4_K_M.gguf

# 3. scripts + agent + user service
./scripts/setup-ai-stack.sh        # copies into $HOME/llama-qwen, ~/.local/bin, ~/.config/systemd/user

systemctl --user daemon-reload
systemctl --user enable --now llama-qwen.service
```

## Daily use
```bash
systemctl --user status llama-qwen.service        # server health
curl -s http://127.0.0.1:11434/v1/models          # endpoint check
cd ~/AI_Workspace && qwen-agent                    # start the agent (worklog.md is auto-maintained)
```

## Notes / gotchas
- `llama-cpp b6153` errors on `--flash-attn on` and `--cache-type-v q8_0` here — the launcher
  deliberately omits them. Re-test before re-enabling.
- Keep `-np 1` (single slot) — tiny model + limited RAM; parallel slots bloat KV cache.
- 1.5B is intentionally small for on-device speed/RAM; swap profiles for bigger models.
- The agent's default `run_python` interpreter is `$SAGE_ENV/bin/python` if present, else
  `python3`; set `SAGE_ENV` to change it.
