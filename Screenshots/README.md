# Screenshots

Captured on the Galaxy Tab S6 (SM-T860 / `gts6lwifi`), Fedora 44 aarch64 + KDE Plasma Wayland,
mainline Linux 6.12.

| File | Shows |
|---|---|
| `kde-desktop-overview.jpg` | KDE Plasma desktop on the tablet |
| `fastfetch.png` | `fastfetch` system info |
| `local-AI_llama.png` | local llama/qwen agent |
| `octave-root-fitting.png` | Octave root-fitting example |
| `IMG20261213173226.jpg` | device photo |
| `Screenshot_20261213_185842.png` | desktop capture |
| `Screenshot_20261213_203835.png` | desktop capture |
| `Screenshot_20261213_210127.png` | desktop capture |

## Adding more screenshots
1. Capture on the tablet:
   ```bash
   spectacle -b -f -o ~/Pictures/<name>.png      # full screen
   grim -g "$(slurp)" ~/Pictures/<name>.png      # region
   ```
2. Copy into this folder. Use `YYYYMMDD_HHMMSS_<topic>.png` so order is obvious.
3. Add one row to the table above saying what it proves.
4. Keep images small (crop/resize). Never include MACs, serials, tokens, or personal data.

Raw captures are kept outside the repo; only reviewed images belong here.
