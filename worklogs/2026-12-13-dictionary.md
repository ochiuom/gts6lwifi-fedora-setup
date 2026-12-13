# 2026-12-13 — Dictionary (dictd + WordNet 3.0) + spellcheck

## What was added
- `dictionary/setup-dict-spell.sh` — consolidated, idempotent setup (exact working order):
  1. dnf: `hunspell hunspell-en hunspell-en-US hunspell-en-GB aspell aspell-en hyphen hyphen-en
     dictd dictd-server wordnet` (`--skip-unavailable`).
  2. Build the dictd database from WordNet 3.0: parse
     `/usr/share/wordnet-3.0/dict/data.{noun,verb,adj,adv}` with gawk (synset offset = field 1,
     word count = hex field 4, words in `word lex_id` pairs, gloss after ` | `), feed `dictfmt`,
     then `dictzip -f` -> `/usr/share/dict/dictd/wn.{index,dict.dz}`.
  3. Write `/etc/dictd.conf` (database `wn`, localhost only) and `/etc/dict.conf`
     (`server localhost` first, then `server dict.org`).
  4. `systemctl enable --now dictd.service`; verify `dict entropy`.
- `dictionary/README.md`, `docs/18-dictionary-wordnet.md`, `dictionary/zsh-helpers.zsh`.

## Key result
`dict entropy` now works **offline without `-h localhost`** because `/etc/dict.conf` lists
`server localhost` first.

## Zsh helpers
Appended `define` and `spell` to BOTH the reference config (`shell/zdotdir/.zshrc`) and the
embedded config in `shell/setup-zsh-cli.sh` (kept byte-identical):
```zsh
define() { dict "$@" | bat --paging=always --style=plain; }
spell()  { [[ -f "$1" ]] && hunspell -d en_US,en_GB "$1" || echo "$*" | hunspell -d en_US,en_GB -a; }
```

## Gotchas recorded
- `dictfmt`/`dictzip` come from the **`dictd`** package.
- The parse needs `awk`'s `strtonum` -> gawk (Fedora default `awk`).
- Re-runs are safe (`dictfmt` rewrites index/dict; `dictzip -f` recompresses).
- `dictd` is localhost-only (`allow 127.0.0.1`, `allow ::1`, `deny *`).

## Checks
- `bash -n dictionary/setup-dict-spell.sh` -> OK.
- `shell/setup-zsh-cli.sh` still passes `bash -n`; embedded config == file (MATCH);
  `zsh -n shell/zdotdir/.zshrc` -> OK.
