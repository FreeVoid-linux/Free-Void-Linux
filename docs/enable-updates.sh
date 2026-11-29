#!/bin/sh
# FreeVoid: one-time setup for updates on systems installed from the 1.0 ISO.
#   curl -fsSL https://freevoid-linux.github.io/Free-Void-Linux/enable-updates.sh | sudo sh
# Afterwards, update everything with:  freevoid-update
set -e

if [ "$(id -u)" != 0 ]; then
	echo "Please run with sudo:  curl -fsSL https://freevoid-linux.github.io/Free-Void-Linux/enable-updates.sh | sudo sh"
	exit 1
fi
if ! grep -q '^ID="\?freevoid' /etc/os-release 2>/dev/null; then
	echo "This script is only for FreeVoid."
	exit 1
fi

REPO="https://github.com/FreeVoid-linux/Free-Void-Linux/releases/download/repo-current"
KEYFILE="/var/db/xbps/keys/0f:f9:4b:18:5e:5b:eb:e6:26:db:2d:2e:98:f4:3a:e8.plist"

echo "==> Adding the FreeVoid package repository (checked before Void's, so FreeVoid's own packages win)"
mkdir -p /etc/xbps.d
rm -f /etc/xbps.d/10-freevoid.conf
echo "repository=$REPO" > /etc/xbps.d/00-freevoid.conf

echo "==> Installing the FreeVoid signing key"
mkdir -p /var/db/xbps/keys
cat > "$KEYFILE" <<'EOF'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple Computer//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
	<key>public-key</key>
	<data>LS0tLS1CRUdJTiBQVUJMSUMgS0VZLS0tLS0KTUlJQ0lqQU5CZ2txaGtpRzl3MEJBUUVGQUFPQ0FnOEFNSUlDQ2dLQ0FnRUF5ZFAxamRweGlsQWxPMWwvNWJmYgpxZy9rQzM4cW1DWXV3TXJEQ283NEh1MmczMHByNVRhZWVYR0NlZVVta3JJWmNBUnBmMEhvdHB1WG1qOGYxdVk1CnRsbEd3bkdOanlVZGo0SHd6dTVYTzVYZW5SNDFMa3dyTXhCd2lhSnJmQVI5TWtJYjBySzlSVjNHN3Fuc1orR04KNkpQbWdyVXg1ODJuVzBkN3lzQjhKV2NFSzZuYVYvYW9PMHRCS3dyaHBYdlllS0JOQnVYbmRNSURjQ0NzZ3FmcwpVV3gwa0ZKa1BoUFc0R0Y3TDdncUtNZjRlRXN0MTRzMExjTXhFNkl1SmhxcGl2dG1Za01nWkpQYkl3US9BVGJWCjhYS1VPZnF6NkYvVmNqUkhEZ2t3RlNZWUpXSzZxb1lsZ1RKcUtkZHBWbEdEYSsvcUVFNWd4UFRmSHdnQUZHRVQKNXZmSU1BTFBnV0srSG9JUVFoMHBUdkQ1S2tMbm9LSXl2MnUzaUpRanBtS01nYnczUjhpMEhTZ3ByQmlKdEw0RgpFUExlYXlaNUxKVHdRaDhDUktXa1cwemZMMzdtZkNqU3oyZlFSZjNPRmk4cDhjVFVSalJZelNQMndNU01CVHJRCjRiNkxVVzlXcE1obHduNmlvTURoeVplMXZCMHJ3SGk2SDNncWxESi9OVS9tVFZQaSszeGM5QTFEcHpzbXhmUWkKWUwzRUhqL0U3KzJ3VDlFS21JT2p5aEJnM0RESU5vbHE3ZG9nMEM4NzZBOU12OGx3aXJCYkp4ZmFoWlp4REVYZgoxTnhjMm11bzZwYk9sVFo1eVBpMW1QZGZjNDMrR1lBV2JkMnkrY2RqeWd4bVN1bTB0Y0JoN3NmNG56VHg2RTFRCm9IUzFvckREYWlLUlRzSjl2WDNxc0JzQ0F3RUFBUT09Ci0tLS0tRU5EIFBVQkxJQyBLRVktLS0tLQo=</data>
	<key>public-key-size</key>
	<integer>4096</integer>
	<key>signature-by</key>
	<string>FreeVoid &lt;freevoid@localhost&gt;</string>
</dict>
</plist>
EOF

echo "==> Installing the freevoid-update command"
mkdir -p /usr/local/bin
cat > /usr/local/bin/freevoid-update <<'EOF'
#!/bin/sh
# Update FreeVoid: system packages (Void + FreeVoid repos) and Flatpak apps.
set -e
echo "==> Updating the package manager itself"
sudo xbps-install -Syu xbps
echo "==> Updating system packages"
sudo xbps-install -Su
echo "==> Updating Flatpak apps (Heroic, Sober, Voidstrap, ...)"
flatpak update -y
echo "==> Done. If the kernel was updated, reboot to use it."
EOF
chmod 755 /usr/local/bin/freevoid-update

echo "==> Refreshing package lists"
xbps-install -S

echo "==> Installing Void's standard kernel as a backup (always gets security fixes)"
xbps-install -y linux

echo
echo "All set. From now on, run:  freevoid-update"
