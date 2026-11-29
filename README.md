<p align="center"><img src="branding/freevoid-logo.png" width="260" alt="FreeVoid logo"></p>

# FreeVoid

A minimal, gaming-focused Linux distribution based on **Void Linux** (glibc, runit),
with the **zen kernel** and a ready-to-use **Hyprland** desktop.

## What you get

- **Linux 7.3 zen kernel** (low-latency desktop/gaming tuning)
- **Hyprland 0.57** with the **[Serpantinum](https://github.com/ilyamiro/serpantinum)** shell: bar, launcher,
  notifications, lock screen, dock and colors generated from your wallpaper
- **Gaming ready:** Steam, GameMode, MangoHud, Heroic Games Launcher, Sober + Voidstrap (Roblox)
- **Apps:** Firefox, kitty, VLC, Thunar
- **Automatic NVIDIA driver setup:** the installer detects your GPU and installs the right driver
  (RTX/GTX 16xx and newer, GTX 9xx/10xx, or GTX 6xx/7xx), even offline
- **Graphical installer** (Calamares) that opens automatically when the live ISO boots
- Gaming tweaks: `vm.max_map_count` like SteamOS, low swappiness, no split-lock slowdown

## Trying it

Latest: **FreeVoid 1.2**. See [CHANGELOG.md](CHANGELOG.md) for what changed.

**Download page: https://freevoid-linux.github.io/Free-Void-Linux/**


1. Download all `FreeVoid-*.iso.part*` files and the `.sha256` file from **Releases**
   (GitHub limits files to 2 GB, so the 6 GB ISO is split), then join and check them:
   ```sh
   cat FreeVoid-1.2-x86_64.iso.part* > FreeVoid-1.2-x86_64.iso
   sha256sum -c FreeVoid-1.2-x86_64.iso.sha256
   ```
   On Windows: `copy /b FreeVoid-1.2-x86_64.iso.part1 + FreeVoid-1.2-x86_64.iso.part2 + FreeVoid-1.2-x86_64.iso.part3 + FreeVoid-1.2-x86_64.iso.part4 FreeVoid-1.2-x86_64.iso`
2. Write the ISO to a USB stick (8 GB+), for example with
   [Ventoy](https://www.ventoy.net), Fedora Media Writer, or
   `sudo dd if=FreeVoid-*.iso of=/dev/sdX bs=4M status=progress oflag=sync`.
3. Boot it (UEFI). It logs straight into Hyprland and opens the installer.
   Trying it in a VM? Use **QEMU/KVM** (e.g. virt-manager or GNOME Boxes) with 3D acceleration
   (virtio-gpu + OpenGL). **VirtualBox shows a black screen** after the boot menu: its 3D support
   can't run Hyprland.
4. Live session password (if ever asked): `freevoid`.

> ⚠️ Early test release. Installing erases the disk you pick; try it in a VM or on a spare drive first.

### Updates

Keep FreeVoid up to date with one command (system, kernel, Hyprland, apps, Flatpaks):

```sh
freevoid-update
```

**Coming from 1.0 or 1.1?** Older installers never set up the NVIDIA driver, and 1.0 has updates off.
Run once, then reboot:

```sh
curl -fsSL https://freevoid-linux.github.io/Free-Void-Linux/enable-updates.sh | sudo sh   # 1.0 only
freevoid-update
sudo freevoid-gpu-setup                 # NVIDIA cards: installs the right driver
sudo xbps-reconfigure -f linux-zen      # builds it for the zen kernel
```

FreeVoid's own packages (zen kernel, Hyprland, Serpantinum, ...) come from the signed repo in the
[`repo-current`](https://github.com/FreeVoid-linux/Free-Void-Linux/releases/tag/repo-current) release;
everything else comes straight from Void Linux.

### Default shortcuts

| Keys | Action |
|---|---|
| Super + D | App launcher |
| Super + Enter | Terminal (kitty) |
| Super + Q | Close window |
| Super + H | Serpantinum settings |
| Alt + Shift | Switch keyboard layout |

## Building it yourself

FreeVoid is built from a Void Linux host or any Linux with user namespaces
(it was developed on Arch/CachyOS).

```sh
# 1. tools + upstream trees
mkdir -p tools/xbps-static && curl -L https://repo-default.voidlinux.org/static/xbps-static-latest.x86_64-musl.tar.xz | tar -xJ -C tools/xbps-static
git clone https://github.com/void-linux/void-packages.git
git clone https://github.com/void-linux/void-mklive.git
git -C void-mklive checkout $(cat iso/mklive-base-commit.txt) && git -C void-mklive apply --binary ../iso/mklive-freevoid.patch
(cd void-packages && PATH=../tools/xbps-static/usr/bin:$PATH ./xbps-src binary-bootstrap)

# 2. packages (order matters), see pkgs/build.sh
cd pkgs && ./build.sh hyprutils hyprlang hyprwayland-scanner hyprland-protocols hyprwire glaze \
  aquamarine hyprcursor hyprgraphics hyprland hyprtoolkit hyprland-guiutils hyprlock hypridle \
  hyprpaper xdg-desktop-portal-hyprland hyprland-qt-support hyprpolkitagent hyprpicker hyprshot \
  font-jetbrains-mono adw-gtk3 serpantinum-audio serpantinum \
  linux-zen calamares base-files freevoid-system freevoid-hyprland-config freevoid-installer freevoid-base

# 3. ISO (needs root)
sudo ../iso/build-iso.sh
```

`pkgs/build.sh` signs the repository with `keys/freevoid-private.pem` if it exists
(generate your own: `openssl genrsa -out keys/freevoid-private.pem 4096`; keep it private).

## Layout

| Path | What |
|---|---|
| `pkgs/srcpkgs/` | xbps-src templates for every FreeVoid package |
| `pkgs/common/freevoid/` | GCC 14 compatibility header (Void ships GCC 14; Hyprland targets GCC 15) |
| `iso/` | ISO build script, Flatpak post-setup, void-mklive patch |
| `branding/` | Logo, fastfetch logo and config |

## Credits

- [Void Linux](https://voidlinux.org) and void-mklive (BSD-2-Clause)
- [Hyprland](https://hyprland.org) and the hyprwm ecosystem (BSD-3-Clause / LGPL-3.0)
- Desktop shell: [Serpantinum](https://github.com/ilyamiro/serpantinum) and serpantinum-audio by ilyamiro (AGPL-3.0)
- Wallpapers from [Hyprland-Simple-Setup](https://github.com/Firstp1ck/Hyprland-Simple-Setup) by Firstp1ck (GPL-3.0)
- [JetBrains Mono](https://github.com/JetBrains/JetBrainsMono) (OFL-1.1), [adw-gtk3](https://github.com/lassekongo83/adw-gtk3) (LGPL-2.1)
- [zen-kernel](https://github.com/zen-kernel/zen-kernel) (GPL-2.0)
- [Calamares](https://calamares.io) (GPL-3.0), [Heroic](https://heroicgameslauncher.com), [Sober](https://sober.vinegarhq.org), [Voidstrap](https://github.com/KloBraticc/Voidstrap)

FreeVoid's own scripts and configuration: GPL-3.0. Bundled third-party components keep their own licenses (see above).
