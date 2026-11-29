#!/bin/sh
# Run FreeVoid in a window. First run boots the ISO; after installing, run with --installed
# to boot from the virtual disk. Close the window to power off.
D=$(dirname "$(readlink -f "$0")"); ISO=$(ls -t "$D"/../iso/out/FreeVoid-*-x86_64.iso | head -1)
CD="-cdrom $ISO -boot d"; [ "$1" = "--installed" ] && CD=""
exec nice -n 5 qemu-system-x86_64 -name FreeVoid -enable-kvm -machine q35 -cpu host -smp 4 -m 6G \
  -drive if=pflash,format=raw,readonly=on,file=/usr/share/edk2/x64/OVMF_CODE.4m.fd \
  -drive if=pflash,format=raw,file="$D/vars.fd" \
  $CD -drive file="$D/freevoid-disk.qcow2",if=virtio \
  -device virtio-vga-gl -display gtk,gl=on,zoom-to-fit=on \
  -device qemu-xhci -device usb-tablet \
  -nic user,model=virtio-net-pci -audiodev pipewire,id=snd -device intel-hda -device hda-duplex,audiodev=snd
