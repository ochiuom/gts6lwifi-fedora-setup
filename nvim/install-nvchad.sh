#!/usr/bin/env bash
set -euo pipefail

sudo dnf install -y wl-clipboard neovim git unzip curl ripgrep fd-find tree-sitter-cli

mv ~/.config/nvim ~/.config/nvim.bak 2>/dev/null || true
rm -rf ~/.local/state/nvim ~/.local/share/nvim ~/.cache/nvim

git clone https://github.com/NvChad/starter ~/.config/nvim

cat <<'EOF'

Neovim config installed at ~/.config/nvim (old config at ~/.config/nvim.bak).
Start:  nvim
Then in Neovim:
  :MasonInstallAll
  :TSInstallAll
EOF
