#!/usr/bin/env bash
# Canonical entrypoint: delegates to the consolidated, idempotent setup script.
set -euo pipefail
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
exec bash "$HERE/setup-zsh-cli.sh" "$@"
