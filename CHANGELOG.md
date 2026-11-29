# Changelog

All FreeVoid releases. Downloads: <https://freevoid-linux.github.io/Free-Void-Linux/>

## 1.2 — 2026-11-29

First release tested end to end on real hardware (Intel + RTX 3050 laptop).

### Fixed
- **The installer never installed the NVIDIA driver** (1.0, 1.1): it passed a wrong path to the
  driver setup (`@@ROOT@@` instead of Calamares 3.3's `${ROOT}`), which silently did nothing.
- **Black screen with only a cursor** on laptops whose screen is wired to the NVIDIA card (MUX in
  dGPU mode): the live system now ships NVIDIA's GPU firmware and the NVK Vulkan driver.
- Intel GPU firmware is included.

### New
- Installer log kept at `/var/log/Calamares.log`; NVIDIA setup refuses an invalid target.

### Updating from 1.0 / 1.1
1.0 only, once: `curl -fsSL https://freevoid-linux.github.io/Free-Void-Linux/enable-updates.sh | sudo sh`
then (1.0 and 1.1):
```sh
freevoid-update
sudo freevoid-gpu-setup
sudo xbps-reconfigure -f linux-zen
```
and reboot.

## 1.1 — 2026-11-29

### Fixed
- **Hyprland crashed on laptops with two graphics cards** (Intel/AMD + NVIDIA), with
  `zink: failed to choose pdev` / `failed to create dri2 screen` and "Hyprland terminated by signal 6".
  The desktop tried to draw on the NVIDIA card while it still uses the open-source driver (live USB,
  or before the NVIDIA driver is installed), which can't do 3D on RTX 20/30/40 cards.
  Hyprland now starts through `freevoid-session`, which draws on the integrated GPU in that case and
  still uses the NVIDIA card for screens wired to it (laptops with a MUX switch in dGPU mode).
  With the proprietary NVIDIA driver installed, nothing changes.

### New
- **Built-in updates:** FreeVoid's signed package repository and key are preinstalled.
  Update everything with `freevoid-update`.
- The installer adds **Void's standard kernel as a backup** next to the zen kernel (when online).
- ISO named by version: `FreeVoid-1.1-x86_64.iso`.

### Upgrading from 1.0
```sh
curl -fsSL https://freevoid-linux.github.io/Free-Void-Linux/enable-updates.sh | sudo sh
freevoid-update
```
then reboot.

## 1.0 — 2026-11-29

First test release.
- Void Linux base (glibc, runit), Linux 7.3 zen kernel
- Hyprland 0.57 with the Serpantinum shell
- Steam, GameMode, MangoHud, Heroic, Sober + Voidstrap, Firefox, kitty, VLC preinstalled
- Graphical installer (Calamares) that opens automatically on the live system
- Automatic NVIDIA driver setup during install
- Gaming tweaks (`vm.max_map_count`, low swappiness, no split-lock slowdown)
