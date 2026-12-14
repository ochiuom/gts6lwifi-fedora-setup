#!/usr/bin/env bash
set -euo pipefail

flatpak remote-add --user --if-not-exists flathub https://dl.flathub.org/repo/flathub.flatpakrepo
flatpak install --user -y flathub org.octave.Octave

flatpak run --user org.octave.Octave --no-gui --eval "pkg install -forge control"

cat <<'EOF'

Now open the Octave command window and run, in order:

  pkg install -forge struct
  pkg install -forge datatypes
  pkg install -forge statistics
  pkg install -forge optim
  pkg install -forge signal

Verify with:  pkg list
EOF
