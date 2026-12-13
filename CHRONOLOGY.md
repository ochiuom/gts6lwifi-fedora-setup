# Chronology — day zero to now (`gts6lwifi`)

This is the **ordered** path we actually took: sector/firmware backup -> Android replaced by
Fedora -> each device fix -> the app/workflow modules -> the S Pen. For commands, follow the
linked doc; this file is the "what happened in what order and why".

> Ordering rule: **backup first, never flash blind, one change at a time, keep a fallback.**
> The last item (S Pen) is only "safe" because the fallback DTB entry exists.

## At a glance
| # | Step | Outcome | Where |
|---|---|---|---|
| 1 | Read-only partition/sector backup + SHA256 | recoverable device | `docs/02` |
| 2 | Firmware extracted from own dumps | GPU/Wi-Fi/BT blobs ready | `docs/02` |
| 3 | Host prep (macOS + Fedora aarch64 VM) | build environment | `docs/01` |
| 4 | Aloha UEFI boot.img + patched vbmeta | device boots a loader | `docs/03` |
| 5 | Kernel 6.12 build (UFS/USB/GPU fixes) | Image + dtb + modules | `docs/04` |
| 6 | ESP (`sda27`) + Fedora rootfs (`sda30`) | bootable Fedora | `docs/05` |
| 7 | First boot black screen -> PAM/logind fix | KDE Plasma usable | `docs/06` |
| 8 | Wi-Fi + Bluetooth | network | `docs/07` |
| 9 | Audio (UCM longname + S16LE) | speakers/mic | `docs/08` |
| 10 | USB / SSH / Tailscale | remote access | `docs/09` |
| 11 | microSD (`sdhc_2`) + backups | storage | `docs/10` |
| 12 | Troubleshooting catalogue | recovery habits | `docs/11` |
| 13 | Local AI (llama.cpp + qwen-agent) | on-device LLM | `docs/12`, `ai/` |
| 14 | TeX Live (physics/beamer) | compile papers | `docs/13`, `texlive/` |
| 15 | Python / Sage / ROOT | math stack | `docs/14`, `python/` |
| 16 | CLI + GUI packages | daily apps | `docs/15`, `packages/` |
| 17 | zsh + CLI toolchain | shell workflow | `docs/16`, `shell/` |
| 18 | `~/.local/bin` tools (prebuilt) | modern CLI | `docs/17`, `packages/local-bin/` |
| 19 | Offline dictionary (dictd + WordNet) | `dict`, spellcheck | `docs/18`, `dictionary/` |
| 20 | S Pen (Wacom W9021) | pen works | `docs/19`, `spen/` |

## Phase 0 — Before changing anything (Android still boots)
1. **Read-only sector/partition backup.** `dd` every critical partition to
   `raw-partitions/*.img` and hash them (`SHA256SUMS`). This is the "sector firmware copy"
   starting point. `docs/02` §2.1.
2. **Extract firmware from your own dumps** (signed GPU zap, `a630_sqe.fw`, `a640_gmu.bin`,
   `wlanmdsp.mbn`, `board-2.bin`, `crbtfw21.tlv`/`crnv21.bin`, BT MAC). Kept in a private,
   non-git `fw-bundle/`. `docs/02` §2.2.

## Phase 1 — Build the boot chain and kernel
3. **Host prep:** macOS for USB/scp, Fedora aarch64 VM (UTM) for cross-build. `docs/01`.
4. **Boot chain:** build the Project Aloha UEFI `boot.img`, patch `vbmeta` (`flags=3`), flash in
   Download Mode. `docs/03`.
5. **Kernel 6.12:** right defconfig base, apply UFS/USB clock `BRANCH_HALT_SKIP`, GPU fixes,
   build `Image` + DTB + modules, verify DTB before shipping. `docs/04`.

## Phase 2 — Install Fedora and fix first boot
6. **ESP + rootfs:** FAT32 ESP on `sda27` (cache), Fedora KDE rootfs on `sda30` (userdata).
   `docs/05`.
7. **First boot black screen:** not GPU — missing `pam_systemd.so` matched to the installed
   `systemd` version; fix `logind`/session, then KDE works. `docs/06`.

## Phase 3 — Bring device features up (one at a time)
8. **Wi-Fi/BT** (`ath10k_snoc`/WCN3990, qca blobs). `docs/07`.
9. **Audio:** real UCM longname `...SurfaceDuo` + WirePlumber S16LE pin. `docs/08`.
10. **USB/SSH/Tailscale:** macOS ECM+ACM, `TS_DEBUG_FIREWALL_MODE=nftables`. `docs/09`.
11. **microSD:** enable `sdhc_2` DT node; keep backup discipline. `docs/10`.
12. **Troubleshooting:** symptom -> cause -> fix catalogue. `docs/11`.

## Phase 4 — Make it a usable workstation (after the base was stable)
These were added once the system booted reliably; each is a self-contained module with a
worklog on `2026-12-13`.
13. **Local AI** — llama.cpp server + qwen-agent under systemd `--user`. `docs/12`.
14. **TeX Live** — physics/beamer package set + smoke test. `docs/13`.
15. **Python/Sage/ROOT** — Miniforge + dedicated `sage` env. `docs/14`.
16. **Packages** — CLI/GUI dnf lists (`--skip-unavailable`). `docs/15`.
17. **Shell** — consolidated `setup-zsh-cli.sh` (zsh, starship, atuin, thefuck patch). `docs/16`.
18. **`~/.local/bin`** — prebuilt aarch64 release binaries (carapace/navi/yazi/btm/bandwhich/broot).
    `docs/17`.
19. **Dictionary** — `dictd` + WordNet 3.0; `server localhost` first so `dict` works offline.
    `docs/18`.

## Phase 5 — S Pen (Wacom W9021) — newest, done last
The order *within* this step matters (this is where the earlier attempts went wrong):
20. **Enable `i2c14`** -> controller appears as `i2c-6` (`c90000.i2c`). `i2cget -y 6 0x56`
    still fails: **the chip is unpowered.**
21. **Add power:** `regulator-fixed` on **TLMM GPIO 68** (3.3 V, active-high, boot-on) +
    pinctrl (IRQ gpio 5, FWE gpio 11 low) -> chip ACKs.
22. **Add the driver:** build/install `gts7fe_w9021.ko` (read-only), `depmod`, reboot ->
    binds at `0x56`, registers a tablet.
23. **Fix orientation:** measure corners in `libinput` (values are **mm**, not %); final =
    **no** `x-invert`/`y-invert`/`xy-switch`, only `units-per-mm=<100>`.
24. **Deploy safely:** back up DTB to `sm8150-prev.dtb` + `fedora-prev.conf`, flash the new DTB
    to `/dev/sda27` (not `/dev/block/sda27`), `sync`, unmount, reboot. `docs/19`, `spen/`.

## If you redo it from scratch
Do Phases 0-3 exactly in order. Only then add Phase 4 modules. For anything that rewrites the
DTB/module (S Pen, SD, kernel), keep the previous DTB + a `fedora-prev.conf` boot entry and
never touch `abl xbl tz hyp aop modem efs sec_efs persist PIT`.
