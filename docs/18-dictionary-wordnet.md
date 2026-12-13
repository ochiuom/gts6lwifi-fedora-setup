# 18 — Offline dictionary: dictd + WordNet 3.0 (+ spellcheck)

A local `dictd` server serving **WordNet 3.0**, so `dict entropy` resolves offline. Plus
Hunspell/Aspell/Hyphenation for spellchecking. Canonical installer: `dictionary/setup-dict-spell.sh`.

## 18.1 Packages
```bash
sudo dnf install -y --skip-unavailable \
  hunspell hunspell-en hunspell-en-US hunspell-en-GB \
  aspell aspell-en \
  hyphen hyphen-en \
  dictd dictd-server wordnet
```
- `dictd` provides `dictfmt` and `dictzip` (needed to build the database).
- `dictd-server` runs the daemon; `wordnet` provides `/usr/share/wordnet-3.0/dict/data.*`.
- `--skip-unavailable` honours `exclude=kernel*` (no kernel upgrade here anyway).

## 18.2 WordNet 3.0 -> dictd database
WordNet ships four data files (noun/verb/adj/adv). Each synset line starts with an 8-digit
byte offset; field 4 is the hex word count, the words follow in `word lex_id` pairs, and the
gloss is after ` | `. The script parses this with `awk` and feeds `dictfmt`:
```bash
sudo mkdir -p /usr/share/dict/dictd
sudo dictfmt -f --utf8 -s "WordNet 3.0" /usr/share/dict/dictd/wn < <(
  for f in /usr/share/wordnet-3.0/dict/data.{noun,verb,adj,adv}; do
    awk -F ' \\| ' '/^[0-9]{8}/ {
      split($1, a, " ");
      w_cnt = strtonum("0x" a[4]);
      for (i = 1; i <= w_cnt; i++) {
        word = a[3 + 2*i];
        gsub(/_/, " ", word);
        gsub(/\([a-zA-Z]+\)$/, "", word);
        printf "%s\n   (%s) %s\n\n", word, a[3], $2
      }
    }' "$f"
  done
)
sudo dictzip -f /usr/share/dict/dictd/wn.dict
```
Output: `/usr/share/dict/dictd/wn.index` + `wn.dict.dz`. The `gsub(/_/," ")` turns
`hot_dog` into `hot dog`; the second `gsub` strips the trailing POS marker like `(n)`.

## 18.3 Config
`/etc/dictd.conf` (server, localhost only):
```text
global {
  site localhost
}
access {
  allow 127.0.0.1
  allow ::1
  deny *
}
database wn {
  data "/usr/share/dict/dictd/wn.dict.dz"
  index "/usr/share/dict/dictd/wn.index"
}
```
`/etc/dict.conf` (client search order — `localhost` first, so no `-h localhost` needed):
```text
server localhost
server dict.org
```

## 18.4 Enable + verify
```bash
sudo systemctl enable --now dictd.service
dict entropy                 # offline via localhost
dict -h localhost entropy    # explicit
echo colour | hunspell -d en_US,en_GB -a
```

## 18.5 Zsh helpers `define` / `spell`
Appended to the real config (`shell/zdotdir/.zshrc` and the embedded copy in
`shell/setup-zsh-cli.sh`); standalone in `dictionary/zsh-helpers.zsh`:
```zsh
define() { dict "$@" | bat --paging=always --style=plain; }
spell()  { [[ -f "$1" ]] && hunspell -d en_US,en_GB "$1" || echo "$*" | hunspell -d en_US,en_GB -a; }
```
`define word` pipes `dict` through `bat`; `spell file` checks a file, `spell "text"` checks argv.

## 18.6 Troubleshooting
| Symptom | Cause | Fix |
|---|---|---|
| `dictfmt: command not found` | `dictd` package missing | `sudo dnf install dictd` |
| `dict` queries dict.org first / slow | `/etc/dict.conf` order | put `server localhost` first |
| `dictd` fails to start | bad index path / unreadable db | `journalctl -u dictd`; check `wn.index`/`wn.dict.dz` exist |
| `awk: strtonum not found` | non-gawk `awk` | use `gawk` (Fedora default) |
| empty results | database built from wrong files | re-run `setup-dict-spell.sh` |
