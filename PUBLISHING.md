# Publishing Checklist

## Before making the repo public
- [ ] Confirm no firmware blobs/images/dumps are tracked (`git ls-files`).
- [ ] Confirm no secrets: BT MAC, Wi-Fi MAC, serials, tokens, passwords, private keys, personal IPs.
- [ ] Confirm `worklogs/private/` is empty/untracked.
- [ ] Replace `<YOUR NAME>` in MIT license.
- [ ] Decide license split (docs CC BY-SA 4.0, scripts MIT) and keep LICENSE files.
- [ ] Verify scripts with `shellcheck` (optional but recommended).
- [ ] Sanitize command history snippets.
- [ ] Add real photos/screenshots only if they contain no personal data.
- [ ] Add device-specific note: UCM longname may differ; users must check `/proc/asound/cards`.
- [ ] Tag a release after first verified clean boot.

## Recommended public repo metadata
- Name: `gts6lwifi-fedora-setup` (or similar)
- Description: `Fedora Linux (aarch64) on Samsung Galaxy Tab S6 Wi-Fi (gts6lwifi, SM8150) — modular bring-up notes/configs`
- Topics: `samsung`, `galaxy-tab-s6`, `gts6lwifi`, `sm8150`, `mainline-linux`, `fedora`, `aarch64`, `postmarketos-adjacent`, `qualcomm`

## What must never be published
- Proprietary Qualcomm/Samsung firmware blobs
- EFS/modem/persist backups
- Device-unique MACs/serials
- Private SSH/Tailscale keys or auth URLs

## Claiming credit (important)
- Keep `CREDITS.md` and README provenance clear: upstream port is by Bentlybro/Project Aloha contributors.
- State explicitly what *you* validated/fixed (Fedora bring-up troubleshooting) vs what came from upstream.
- Do not copy upstream code/patches into this repo as your own; link to upstream and record your patch notes/diffs.
