#!/usr/bin/env bash
set -euo pipefail

echo "==> [1/6] Installing Fedora RPM packages..."
sudo dnf install -y --skip-unavailable \
  zsh zsh-autosuggestions zsh-syntax-highlighting \
  eza bat ripgrep fd-find dust duf btop fzf zoxide \
  git lazygit tmux aria2 rsync neovim util-linux-user \
  thefuck unzip tar curl python3 file

# Patch thefuck for Python 3.14 (distutils removed in 3.12+)
THEFUCK_UNIX="/usr/lib/python3.14/site-packages/thefuck/system/unix.py"
if [[ -f "$THEFUCK_UNIX" ]]; then
  sudo sed -i 's/from distutils.spawn import find_executable/from shutil import which as find_executable/' "$THEFUCK_UNIX"
fi

echo "==> [2/6] Installing Starship & Atuin..."
mkdir -p "$HOME/.local/bin"
export PATH="$HOME/.local/bin:$PATH"

if ! command -v starship >/dev/null 2>&1; then
  curl -fsSL https://starship.rs/install.sh | sh -s -- -y -b "$HOME/.local/bin"
fi

if ! command -v atuin >/dev/null 2>&1; then
  curl --proto '=https' --tlsv1.2 -LsSf https://setup.atuin.sh | sh
fi

echo "==> [3/6] Installing prebuilt aarch64 CLI binaries..."
install_gh() {
  local repo="$1" pattern="$2"; shift 2
  local url tmp
  url=$(curl -fsSL "https://api.github.com/repos/$repo/releases/latest" | python3 -c "
import sys, json, re
data = json.load(sys.stdin)
for a in data.get('assets', []):
    u = a['browser_download_url']
    if re.search(r'$pattern', u, re.I) and not re.search(r'\.(sha256|sig|pem|sbom|txt|json|deb|rpm)$', u, re.I):
        print(u); break
")
  if [[ -z "$url" ]]; then
    echo "Warning: No matching asset found for $repo"
    return 1
  fi
  echo "  -> Fetching $url"
  tmp=$(mktemp -d)
  curl -fL "$url" -o "$tmp/pkg"
  if [[ "$url" == *.zip ]]; then
    unzip -qo "$tmp/pkg" -d "$tmp"
  else
    tar -xf "$tmp/pkg" -C "$tmp"
  fi
  for bin in "$@"; do
    find "$tmp" -type f -name "$bin" -exec mv -f {} "$HOME/.local/bin/" \;
  done
  rm -rf "$tmp"
}

# Broot (official direct aarch64 binary)
curl -fL "https://dystroy.org/broot/download/aarch64-unknown-linux-gnu/broot" -o "$HOME/.local/bin/broot"

# GitHub release binaries
install_gh "carapace-sh/carapace-bin" "linux_(arm64|aarch64)\.tar\.gz$" carapace
install_gh "denisidoro/navi"          "(aarch64|arm64).*linux.*\.tar\.gz$" navi
install_gh "sxyazi/yazi"              "aarch64-unknown-linux-gnu\.zip$" yazi ya
install_gh "ClementTsang/bottom"      "aarch64-unknown-linux-gnu\.tar\.gz$" btm
install_gh "imsnif/bandwhich"         "aarch64-unknown-linux-gnu\.tar\.gz$" bandwhich

chmod +x "$HOME/.local/bin/"{broot,carapace,navi,yazi,ya,btm,bandwhich} 2>/dev/null || true

echo "==> [4/6] Configuring ZDOTDIR and cleaning stub dotfiles..."
rm -f "$HOME/.zshrc" "$HOME/.zprofile" "$HOME/.zlogin" "$HOME/.zlogout"
mkdir -p "$HOME/.config/zsh" "$HOME/.config/atuin" "$HOME/.local/state/zsh"

printf 'export ZDOTDIR="$HOME/.config/zsh"\n' > "$HOME/.zshenv"

# Generate broot shell launcher
"$HOME/.local/bin/broot" --install >/dev/null 2>&1 || true
rm -f "$HOME/.zshrc"

echo "==> [5/6] Writing Starship, Atuin, and Zsh configs..."
cat << 'EOF' > "$HOME/.config/starship.toml"
add_newline = false
command_timeout = 1000
format = "$directory$git_branch$git_status$nix_shell$python$cmd_duration$line_break$character"

[nix_shell]
symbol = "❄ "
format = "via [$symbol$state( \\($name\\))]($style) "
EOF

cat << 'EOF' > "$HOME/.config/atuin/config.toml"
style = "compact"
inline_height = 15
ctrl_n_shortcuts = true
EOF

cat << 'EOF' > "$HOME/.config/zsh/.zshrc"
# ── Environment Variables ───────────────────────────────────────────────────
export PATH="$HOME/.local/bin:$HOME/.cargo/bin:$PATH"
export EDITOR="nvim"
export VISUAL="nvim"
export CLICOLOR="1"
export LESS="-RFMX"
export FZF_DEFAULT_OPTS="--height 40% --layout=reverse --border --inline-info --color=header:italic"
export FZF_COMPLETION_TRIGGER="**"
export QT_QPA_PLATFORM="wayland;xcb"

# ── Shell Options & History ───────────────────────────────────────────────────
setopt INTERACTIVE_COMMENTS
HISTFILE="$HOME/.local/state/zsh/history"
HISTSIZE=50000
SAVEHIST=50000
setopt EXTENDED_HISTORY
setopt HIST_IGNORE_DUPS
setopt HIST_IGNORE_ALL_DUPS
setopt HIST_IGNORE_SPACE
setopt SHARE_HISTORY

# ── Completion & Keybindings ──────────────────────────────────────────────────
autoload -Uz compinit && compinit
zstyle ':completion:*' matcher-list 'm:{a-zA-Z}={A-Za-z}' 'r:|[._-]=* r:|=*'
zstyle ':completion:*' menu select

bindkey "^[[1;5C" forward-word
bindkey "^[[1;5D" backward-word
bindkey "^[[H"    beginning-of-line
bindkey "^[[F"    end-of-line
bindkey "^[[3~"   delete-char

# ── Plugins (Fedora system paths) ─────────────────────────────────────────────
[[ -f /usr/share/zsh-autosuggestions/zsh-autosuggestions.zsh ]] && \
  source /usr/share/zsh-autosuggestions/zsh-autosuggestions.zsh
[[ -f /usr/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh ]] && \
  source /usr/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh

# ── Aliases ───────────────────────────────────────────────────────────────────
alias ..="cd .."
alias ...="cd ../.."
alias ~="cd ~"
alias c="clear"
alias j="zi"
alias cp="cp -i"
alias mv="mv -i"
alias rm="rm -i"
alias reload='source "$ZDOTDIR/.zshrc"'

# Listing (eza)
alias ls="eza -a --icons --group-directories-first"
alias ll="eza -l --icons --group-directories-first --time-style=long-iso --git"
alias lt="eza -T --level=2 --icons"
alias la="eza -A --icons"
alias l="eza --icons"

# Modern Replacements
alias cat="bat --paging=never"
alias grep="rg"
alias top="btop"
alias find="fd"
alias du="dust"
alias df="duf"
alias br="broot"
alias nav="navi"
alias f="fuck"
alias a2="aria2c -x 16 -s 16 -k 1M"

# Git & Tmux
alias gs="git status -sb"
alias ga="git add ."
alias gc="git commit -m"
alias gp="git push"
alias gd="git diff"
alias gds="git diff --staged"
alias gl="git log --oneline --graph --decorate -n 20"
alias lg="lazygit"
alias ta="tmux attach || tmux new-session -s main"
alias tn="tmux new-session -s"
alias tl="tmux list-sessions"
alias tk="tmux kill-session -t"

# System & Tablet Diagnostics
alias cleanram="sudo sync; echo 3 | sudo tee /proc/sys/vm/drop_caches > /dev/null && echo 'RAM caches cleared'"
alias clean-journal="sudo journalctl --vacuum-time=7d"
alias big="sudo du -ahx / | sort -rh | head -n 20"
alias lsblk="lsblk -e7"
alias bootload="systemd-analyze blame | head -n 10"
alias zstat="zramctl"
alias battery="upower -i \$(upower -e | grep -E 'battery|max17042' | head -n1) | grep -E 'state|to empty|percentage'"
alias watts="upower -i \$(upower -e | grep -E 'battery|max17042' | head -n1) | grep energy-rate"

# Encrypted Vaults (gocryptfs)
alias unlockv="gocryptfs ~/Documents/.vault ~/Documents/Vault"
alias lockv="fusermount -u -z ~/Documents/Vault"
alias torrent-open="gocryptfs ~/Videos/.cache ~/Videos/Fragments"
alias torrent-play="(mountpoint -q ~/Videos/Fragments || gocryptfs ~/Videos/.cache ~/Videos/Fragments) && mpv ~/Videos/Fragments"
alias torrent-close="fusermount -u -z ~/Videos/Fragments"

# ── Shared Terminal UI Primitives ─────────────────────────────────────────────
_ui_width() {
  local w=${COLUMNS:-$(tput cols 2>/dev/null || echo 72)}
  (( w > 88 )) && w=88
  echo "$w"
}

_ui_banner() {
  local title="$1" subtitle="$2"
  local w=$(_ui_width)
  local line=$(printf '─%.0s' {1..$w})
  print -P "\n%F{cyan}$line%f"
  print -P "  %B%F{cyan}$title%f%b"
  [[ -n "$subtitle" ]] && print -P "  %F{244}$subtitle%f"
  print -P "%F{cyan}$line%f"
}

_ui_section() {
  local label="$1"
  local w=$(_ui_width)
  local line=$(printf '─%.0s' {1..$w})
  print -P "\n%B%F{blue}$label%f%b"
  print -P "%F{238}$line%f"
}

# ── fzf Helpers & Zsh Widgets ─────────────────────────────────────────────────
fif() {
  rg --files-with-matches --no-messages "$1" \
    | fzf --preview "rg --ignore-case --pretty --context 10 '$1' {}" \
    | xargs -r nvim
}

glog() {
  git log --graph --color=always \
    --format="%C(auto)%h%d %s %C(black)%C(bold)%cr" "$@" \
    | fzf --ansi --no-sort --reverse --tiebreak=index \
        --preview 'git show --color=always $(echo {} | grep -oE "[a-f0-9]{7,}" | head -1)' \
        --preview-window=right:60%
}

_fzf_cd_widget() {
  local dir
  dir=$(fd -t d | fzf --preview 'eza --tree --level=2 --icons {}' --preview-window=right:50%)
  if [[ -n "$dir" ]]; then
    cd "$dir"
    zle reset-prompt
  fi
}
zle -N _fzf_cd_widget
bindkey '^F' _fzf_cd_widget

_zoxide_zi_widget() {
  zi
  zle reset-prompt
}
zle -N _zoxide_zi_widget
bindkey '\ec' _zoxide_zi_widget

# ── usage / clean-all / UP / syncto ───────────────────────────────────────────
usage() {
  _ui_banner "💽  STORAGE DASHBOARD" "$(hostname) • $(date '+%Y-%m-%d %H:%M')"
  _ui_section "Filesystems"
  duf --only local
  _ui_section "Home Directory (Top 12)"
  dust ~ -d 1 -n 12 -x
  if [[ -d ~/.var/app ]]; then
    _ui_section "Flatpak Apps (Top 10)"
    dust ~/.var/app -d 1 -n 10 -x
  fi
  echo ""
}

clean-all() {
  setopt local_options null_glob
  local before_avail=$(command df -h / | awk 'NR==2 {print $4}')
  _ui_banner "🧹  SYSTEM CLEANUP" "Free space before: $before_avail"
  rm -rf ~/.cache/librewolf/*.default*/cache2
  print -P "  %F{green}✔%f Browser caches cleared"
  sudo journalctl --vacuum-time=7d >/dev/null 2>&1
  print -P "  %F{green}✔%f Systemd journal vacuumed (7d)"
  sudo dnf autoremove -y >/dev/null 2>&1 && sudo dnf clean all >/dev/null 2>&1
  print -P "  %F{green}✔%f DNF cache & unused packages cleaned"
  command -v flatpak >/dev/null && flatpak uninstall --unused -y >/dev/null 2>&1
  print -P "  %F{green}✔%f Unused Flatpak runtimes removed"
  local after_avail=$(command df -h / | awk 'NR==2 {print $4}')
  _ui_banner "✅  CLEANUP COMPLETE" "Free space: $before_avail → $after_avail"
}

UP() {
  local total_start=$(date +%s)
  local failed=()
  _up_run() {
    local label="$1"; shift
    local step_start=$(date +%s)
    print -P "\n%B%F{yellow}▶%f $label%b"
    if "$@"; then
      local dt=$(( $(date +%s) - step_start ))
      print -P "  %B%F{green}✔ OK%f%b %F{244}(${dt}s)%f"
    else
      local dt=$(( $(date +%s) - step_start ))
      print -P "  %B%F{red}✘ FAILED%f%b %F{244}(${dt}s)%f"
      failed+=("$label")
    fi
  }
  _ui_banner "🚀  SYSTEM UPGRADE" "Host: $(hostname) • $(date '+%Y-%m-%d %H:%M:%S')"
  _up_run "Update Fedora Packages"      sudo dnf upgrade --refresh -y
  _up_run "Update Flatpak Applications" bash -c "flatpak update -y && flatpak uninstall --unused -y"
  _up_run "Clean Unused Packages"       sudo dnf autoremove -y
  local elapsed=$(( $(date +%s) - total_start ))
  local summary="Total time: $(( elapsed / 60 ))m $(( elapsed % 60 ))s"
  if (( ${#failed[@]} == 0 )); then
    _ui_banner "✅  UPGRADE COMPLETE" "$summary"
  else
    _ui_banner "⚠️  UPGRADE FINISHED WITH ERRORS" "$summary • Failed: ${(j:, :)failed}"
    return 1
  fi
}

syncto() {
  local src="$1" dest="$2" label="$3"
  _ui_banner "🔄  RSYNC → $label" "$src  →  $dest"
  rsync -avz --delete --info=progress2 --human-readable "$src" "$dest" 2>&1 \
    | while IFS= read -r line; do
        if   [[ "$line" =~ ^deleting ]];               then print -P "  %F{red}$line%f"
        elif [[ "$line" =~ (bytes/sec|total size) ]]; then print -P "  %B%F{green}$line%f%b"
        elif [[ "$line" =~ ^(sending|receiving) ]];     then print -P "  %F{cyan}$line%f"
        else echo "  $line"
        fi
      done
  print -P "\n%B%F{green}✔ Sync complete:%f%b $label\n"
}

# ── Tool Hooks ────────────────────────────────────────────────────────────────
command -v fzf      >/dev/null && source <(fzf --zsh)
command -v zoxide   >/dev/null && eval "$(zoxide init zsh)"
command -v starship >/dev/null && eval "$(starship init zsh)"
command -v atuin    >/dev/null && eval "$(atuin init zsh --disable-up-arrow)"
command -v thefuck  >/dev/null && eval "$(thefuck --alias)"
command -v carapace >/dev/null && source <(carapace _carapace)
[[ -f ~/.config/broot/launcher/bash/br ]] && source ~/.config/broot/launcher/bash/br

# ── Dictionary & Spellcheck Helpers ───────────────────────────────────────────
define() { dict "$@" | bat --paging=always --style=plain; }
spell()  { [[ -f "$1" ]] && hunspell -d en_US,en_GB "$1" || echo "$*" | hunspell -d en_US,en_GB -a; }
EOF

echo "==> [6/6] Setting Zsh as default shell & verifying binaries..."
sudo usermod -s /usr/bin/zsh "$USER"

for bin in zsh starship atuin eza bat rg fd dust duf btop fzf zoxide broot carapace navi yazi btm bandwhich thefuck; do
  if command -v "$bin" >/dev/null 2>&1; then
    printf "  [OK]   %-12s -> %s\n" "$bin" "$(command -v "$bin")"
  else
    printf "  [MISS] %-12s\n" "$bin"
  fi
done

echo ""
echo "Done. Run 'exec zsh -l' to reload into your configured shell."
