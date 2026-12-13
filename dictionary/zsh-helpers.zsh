
# ── Dictionary & Spellcheck Helpers ───────────────────────────────────────────
define() { dict "$@" | bat --paging=always --style=plain; }
spell()  { [[ -f "$1" ]] && hunspell -d en_US,en_GB "$1" || echo "$*" | hunspell -d en_US,en_GB -a; }
