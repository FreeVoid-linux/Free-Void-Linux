#!/bin/bash
# Build the FreeVoid live ISO.  Run as root:  sudo ~/FreeVoid/iso/build-iso.sh
set -euo pipefail
# be gentle with the desktop: lowest CPU and disk priority
# Hard limits via a systemd scope (cgroups), because the heavy part is disk I/O through
# loop devices, which nice/ionice alone don't control. These kept the desktop usable.
if [ -z "${FV_NICED:-}" ]; then
  DISK=$(lsblk -no PKNAME "$(findmnt -no SOURCE -T /home/flankzy/FreeVoid | sed 's/\[.*//')" | head -1)
  exec systemd-run --scope --quiet -p CPUQuota=400% -p MemoryHigh=5G -p MemoryMax=6G \
    -p IOWeight=10 ${DISK:+-p "IOWriteBandwidthMax=/dev/$DISK 150M"} \
    env FV_NICED=1 nice -n 19 ionice -c 3 "$0" "$@"
fi
FV=/home/flankzy/FreeVoid; ISO=$FV/iso; LOCAL=$FV/void-packages/hostdir/binpkgs
V=https://repo-default.voidlinux.org/current
export PATH=$FV/tools/xbps-static/usr/bin:$PATH XBPS_ARCH=x86_64

mkdir -p $ISO/cache $ISO/out $ISO/extra/freevoid-repo
[ -s $ISO/cache/Voidstrap.flatpak ] || curl -fL -o $ISO/cache/Voidstrap.flatpak \
  https://github.com/KloBraticc/Voidstrap/releases/download/v1.1.3.7/Voidstrap_1.1.3.7_x86_64.flatpak

# offline NVIDIA drivers for the installer (all three branches + their dependencies)
# pre-trust Void's signing key so xbps never stops to ask
mkdir -p $ISO/gpu-root/var/db/xbps/keys
cp $FV/tools/xbps-static/var/db/xbps/keys/*.plist $ISO/gpu-root/var/db/xbps/keys/
xbps-install -S -y -D -r $ISO/gpu-root </dev/null -c $ISO/extra/freevoid-repo \
  --repository=$V --repository=$V/nonfree --repository=$V/multilib --repository=$V/multilib/nonfree \
  nvidia nvidia-libs-32bit nvidia580 nvidia580-libs-32bit nvidia470 nvidia470-libs-32bit || true
xbps-rindex -a $ISO/extra/freevoid-repo/*.xbps

PKGS="freevoid-base freevoid-installer"
# NOTE: mklive prepends each -r, so the LAST -r is searched FIRST (FreeVoid repo must win)
cd $FV/void-mklive
rm -rf mklive-build.*  # leftovers from failed runs
FREEVOID_ISO_EXTRA=$ISO/extra ./mklive.sh -a x86_64 -v linux-zen \
  -r $V/multilib/nonfree -r $V/multilib -r $V/nonfree -r $V -r $LOCAL \
  -p "$PKGS" \
  -S "dbus polkitd NetworkManager bluetoothd greetd" \
  -I $ISO/include -x $ISO/postsetup.sh \
  -T "FreeVoid" -k us -l en_US.UTF-8 -s zstd \
  -o $ISO/out/FreeVoid-${FREEVOID_VERSION:-1.1}-x86_64.iso
