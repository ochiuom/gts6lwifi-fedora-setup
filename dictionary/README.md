# Dictionary (dictd + WordNet 3.0) + spellcheck

Offline dictionary lookups via a local `dictd` server serving **WordNet 3.0**, plus
Hunspell/Aspell/Hyphenation for spellchecking. After setup, `dict entropy` works **without**
`-h localhost` because `/etc/dict.conf` lists `server localhost` first.

## Install (one command)
```bash
./dictionary/setup-dict-spell.sh
```
This is the exact working order:
1. `dnf install -y --skip-unavailable hunspell hunspell-en hunspell-en-US hunspell-en-GB
   aspell aspell-en hyphen hyphen-en dictd dictd-server wordnet`.
2. Convert WordNet 3.0 synsets into a dictd database at
   `/usr/share/dict/dictd/wn.{index,dict.dz}` using `dictfmt` + `dictzip` (both come from the
   `dictd` package; source data is `/usr/share/wordnet-3.0/dict/data.{noun,verb,adj,adv}`).
3. Write `/etc/dictd.conf` (database `wn`, localhost only) and `/etc/dict.conf`
   (`server localhost` then `server dict.org`).
4. `systemctl enable --now dictd.service` and verify with `dict entropy`.

## Verify
```bash
systemctl status dictd --no-pager
dict entropy                 # offline, uses localhost via /etc/dict.conf
dict -h localhost entropy    # explicit local server
echo colour | hunspell -d en_US,en_GB -a
```

## Zsh helpers
`define` and `spell` are already appended to the shell config (see `shell/zdotdir/.zshrc`
and the embedded copy in `shell/setup-zsh-cli.sh`):
```zsh
define() { dict "$@" | bat --paging=always --style=plain; }
spell()  { [[ -f "$1" ]] && hunspell -d en_US,en_GB "$1" || echo "$*" | hunspell -d en_US,en_GB -a; }
```
Standalone copy: `dictionary/zsh-helpers.zsh`. Apply it with:
```bash
cat dictionary/zsh-helpers.zsh >> ~/.config/zsh/.zshrc && reload
```

## Notes / gotchas
- `dictfmt`/`dictzip` are in the **`dictd`** package; if `dictfmt: command not found`, install `dictd`.
- The WordNet parse uses `awk`'s `strtonum` (gawk), which is the Fedora default `awk`.
- Re-running the script is safe: `dictfmt` rewrites `wn.index`/`wn.dict` and `dictzip -f` recompresses.
- `dictd` binds to localhost only (`allow 127.0.0.1`, `allow ::1`, `deny *`) — no network exposure.
- If `dict` still hits dict.org first, confirm `/etc/dict.conf` starts with `server localhost`.
