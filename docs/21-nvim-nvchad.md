# 21 — Neovim + NvChad starter

## 21.1 Install
```bash
./nvim/install-nvchad.sh
```

Equivalent manual steps:
```bash
sudo dnf install -y wl-clipboard neovim git unzip curl ripgrep fd-find tree-sitter-cli

mv ~/.config/nvim ~/.config/nvim.bak 2>/dev/null
rm -rf ~/.local/state/nvim ~/.local/share/nvim ~/.cache/nvim

git clone https://github.com/NvChad/starter ~/.config/nvim
```

## 21.2 First launch
```bash
nvim
```
Then, inside Neovim:
```vim
:MasonInstallAll
:TSInstallAll
```

## 21.3 Notes
- Previous config is kept at `~/.config/nvim.bak`.
- Both `:...InstallAll` commands need network access.
- Re-run after config updates to refresh LSPs/parsers.

See `nvim/README.md` for the module index.
