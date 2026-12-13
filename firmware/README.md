# Firmware (NOT included)

This repo does not include proprietary firmware or device-unique calibration data.

## Required (obtain from your own device dumps)
- Adreno a640 zap shader (`a640_zap.mdt` + `.b00-.b02`) — device-signed
- `a630_sqe.fw`, `a640_gmu.bin` (uncompressed where required)
- WCN3990 Wi-Fi: `wlanmdsp.mbn`, `board-2.bin` (gts6l)
- QCA BT: `crbtfw21.tlv`, `crnv21.bin` (and `*01*` aliases if used)
- ADSP/CDSP/Venus/modem DSP files per mainline gts6l docs

## Device-unique (never publish)
- BT MAC (`/etc/tabs6-bt-address`)
- modem/efs/sec_efs/persist partitions
- any serials/tokens

## Local layout (private)
```text
fw-bundle/
  gts6l/
  wlan/
  bt/
  tools/
```
Keep checksums (`sha256sum`) for every blob you use.
