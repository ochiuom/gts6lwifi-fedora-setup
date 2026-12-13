# 07 — Wi-Fi and Bluetooth

## Wi-Fi (WCN3990 / ath10k_snoc)
Required:
- `wlanmdsp.mbn` in `/lib/firmware/` and `/lib/firmware/qcom/sm8150/gts6l/`
- `board-2.bin` for gts6l in `/lib/firmware/ath10k/WCN3990/hw1.0/`
- `tqftpserv` running (serves DSP firmware over QRTR)
- `rmtfs` / QRTR available
- `tabs6-wifi.service`, `NetworkManager.service` enabled

## Bluetooth
Required:
- `qca/crbtfw21.tlv` and `qca/crnv21.bin` (also copy as `crbtfw01.tlv`/`crnv01.bin` if needed)
- device BT MAC in `/etc/tabs6-bt-address` (mode 600) — device-unique, do not publish
- `tabs6-bt-addr.service`, `bluetooth.service` enabled

## Enable services
```bash
sudo systemctl enable --now tqftpserv.service tabs6-wifi.service tabs6-bt-addr.service NetworkManager.service bluetooth.service
sudo rfkill unblock all
```

## Verify
```bash
nmcli device
nmcli device wifi list
bluetoothctl show
systemctl status tqftpserv tabs6-wifi tabs6-bt-addr bluetooth --no-pager
```

## Notes
- Keep firmware uncompressed where required.
- If Wi-Fi fails, check `dmesg | grep -iE 'ath10k|wcn3990|qrtr|tqftp'`.
