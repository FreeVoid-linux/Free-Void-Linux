#!/bin/bash
# FreeVoid ISO post-setup (run by mklive as root with the rootfs path): preinstall Flatpaks.
set -euo pipefail
R="$1"; HERE=$(dirname "$(readlink -f "$0")")
# mklive may already have /dev /proc /sys mounted: only mount (and later unmount) what is missing
MOUNTED=()
for f in dev proc sys; do
  if ! mountpoint -q "$R/$f"; then mount --rbind /$f "$R/$f"; mount --make-rslave "$R/$f"; MOUNTED+=("$f"); fi
done
cp -L /etc/resolv.conf "$R/etc/resolv.conf"
cleanup() { for f in "${MOUNTED[@]}"; do umount -R "$R/$f" 2>/dev/null || true; done; rm -f "$R/etc/resolv.conf"; }
trap cleanup EXIT

chroot "$R" flatpak remote-add --system --if-not-exists flathub https://dl.flathub.org/repo/flathub.flatpakrepo
chroot "$R" flatpak install --system -y --noninteractive flathub com.heroicgameslauncher.hgl org.vinegarhq.Sober
# Voidstrap is distributed as a Flatpak bundle on its GitHub releases
cp "$HERE/cache/Voidstrap.flatpak" "$R/tmp/Voidstrap.flatpak"
chroot "$R" flatpak install --system -y --noninteractive /tmp/Voidstrap.flatpak
rm -f "$R/tmp/Voidstrap.flatpak"
chroot "$R" flatpak list --system --app
