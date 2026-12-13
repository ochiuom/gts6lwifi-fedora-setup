#!/usr/bin/env bash
set -euo pipefail

# 1. Install Hunspell, Aspell, Hyphenation, dictd, and WordNet
sudo dnf install -y --skip-unavailable \
  hunspell hunspell-en hunspell-en-US hunspell-en-GB \
  aspell aspell-en \
  hyphen hyphen-en \
  dictd dictd-server wordnet

# 2. Format WordNet 3.0 synsets into /usr/share/dict/dictd/wn.{index,dict.dz}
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

# 3. Configure dictd server and local dict client
sudo tee /etc/dictd.conf > /dev/null << 'EOF'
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
EOF

sudo tee /etc/dict.conf > /dev/null << 'EOF'
server localhost
server dict.org
EOF

# 4. Enable, start, and verify
sudo systemctl enable --now dictd.service
dict entropy
