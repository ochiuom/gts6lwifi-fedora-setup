# 02 — Backup and Firmware Extraction

## 2.1 Read-only partition backup (mandatory)
From TWRP/adb root shell:
```bash
adb shell "ls -la /dev/block/by-name/" > "$HOME/tab-s6-linux-files/worklogs/by-name.txt"

for p in boot vbmeta cache userdata abl xbl tz hyp aop modem efs sec_efs persist; do
  echo "dumping $p"
  adb shell "dd if=/dev/block/by-name/$p bs=4M 2>/dev/null" > "$HOME/tab-s6-linux-files/raw-partitions/${p}.img"
done

(cd "$HOME/tab-s6-linux-files/raw-partitions" && shasum -a 256 *.img > SHA256SUMS)
```

## 2.2 Firmware to extract (from your own dumps)
Place extracted files under a private `fw-bundle/` (NOT in git):

| Need | Example destination |
|---|---|
| `a640_zap.mdt` + `.b00-.b02` (signed, device-specific) | `/lib/firmware/qcom/sm8150/gts6lwifi/` |
| `a630_sqe.fw` (uncompressed) | `/lib/firmware/qcom/` |
| `a640_gmu.bin` (uncompressed) | `/lib/firmware/qcom/` |
| `wlanmdsp.mbn` | `/lib/firmware/` and `/lib/firmware/qcom/sm8150/gts6l/` |
| `board-2.bin` (gts6l) | `/lib/firmware/ath10k/WCN3990/hw1.0/board-2.bin` |
| `crbtfw21.tlv`, `crnv21.bin` (+ *01 aliases) | `/lib/firmware/qca/` |
| BT MAC | `/etc/tabs6-bt-address` (mode 600) |

## 2.3 Rules
- Do not redistribute proprietary blobs.
- Uncompress `.xz` firmware when kernel lacks `CONFIG_FW_LOADER_COMPRESS`.
- Keep `SHA256SUMS` for every image/blob you rely on.
