# Neovim + NvChad starter

Minimal Neovim setup on the tablet: system tools from dnf, then the official NvChad starter
config. Mason installs LSPs/formatters, Tree-sitter installs parsers.

## Install
```bash
./nvim/install-nvchad.sh
```

Or manually:
```bash
sudo dnf install -y wl-clipboard neovim git unzip curl ripgrep fd-find tree-sitter-cli

mv ~/.config/nvim ~/.config/nvim.bak 2>/dev/null
rm -rf ~/.local/state/nvim ~/.local/share/nvim ~/.cache/nvim

git clone https://github.com/NvChad/starter ~/.config/nvim
nvim
```

Then inside Neovim (`:` commands):
```vim
:MasonInstallAll
:TSInstallAll
```

## Notes
- Existing config is moved to `~/.config/nvim.bak`, not deleted.
- `:MasonInstallAll` and `:TSInstallAll` need network access.
- Re-run them after updating NvChad to refresh tools/parsers.
