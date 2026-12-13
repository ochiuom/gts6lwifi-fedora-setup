#!/usr/bin/env bash
set -euo pipefail
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
MODULE="${AI_MODULE:-qwen2.5-1.5b}"
exec "${HERE}/llama-server-run.sh" "$MODULE" "$@"
