# Changelog

All FreeVoid releases. Downloads: <https://freevoid-linux.github.io/Free-Void-Linux/>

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
