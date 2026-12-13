# 09 — USB, SSH, Tailscale

## USB gadget (macOS)
- dwc3 is OTG/role-switch; role may default to none/device depending on state.
- The repo's RNDIS recipe is Windows-oriented; **macOS needs ECM** (RNDIS won't enumerate). Keep ACM for serial.
- Use `tools/usb-role` / `/usr/local/bin/usb-role` to set device mode.

Checks:
```bash
cat /sys/class/usb_role/*/role
cat /sys/class/udc/a600000.usb/state   # configured = host enumerated
dmesg | grep -iE 'dwc3|udc|gadget|configfs'
```

Bring up (ECM+ACM gadget script):
```bash
sudo /usr/local/bin/tabs6-usb-gadget.sh
sudo ip addr replace 169.254.10.2/16 dev usb0
sudo ip link set usb0 up
```

## SSH
```bash
sudo systemctl unmask sshd
sudo systemctl enable --now sshd
ip -br addr show wlan0
```

## Tailscale (custom kernel)
Install and use nftables firewall mode if iptables fails:
```bash
sudo dnf install -y tailscale
sudo mkdir -p /etc/systemd/system/tailscaled.service.d
printf '[Service]\nEnvironment="TS_DEBUG_FIREWALL_MODE=nftables"\n' | \
  sudo tee /etc/systemd/system/tailscaled.service.d/firewall.conf
sudo systemctl daemon-reload
sudo systemctl enable --now tailscaled
sudo tailscale up
sudo tailscale set --ssh=false
```

If using MagicDNS, unmask/enable `systemd-resolved` and link stub resolv.conf.
