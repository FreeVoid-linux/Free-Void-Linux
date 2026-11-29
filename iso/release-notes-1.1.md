## FreeVoid 1.1

### Fixed
- **Hyprland crashed on laptops with two graphics cards** (Intel/AMD + NVIDIA), with
  `zink: failed to choose pdev` / `failed to create dri2 screen` and "Hyprland terminated by signal 6".
  The desktop tried to draw on the NVIDIA card while it still uses the open-source driver (live USB,
  or before the NVIDIA driver is installed), which can't do 3D on RTX 20/30/40 cards.
  FreeVoid now starts Hyprland through `freevoid-session`, which draws on the integrated GPU in that
  case and still uses the NVIDIA card for screens wired to it (laptops with a MUX switch in dGPU mode).
  With the proprietary NVIDIA driver installed, nothing changes.

### New
- **Updates are built in.** FreeVoid's signed package repository and key come preinstalled.
  Update everything (system, kernel, Hyprland, apps, Flatpaks) with:
  ```
  freevoid-update
  ```
- The installer adds **Void's standard kernel as a backup** next to the zen kernel (needs internet
  during install), so there's always a kernel with the latest security fixes.
- The ISO is now named by version: `FreeVoid-1.1-x86_64.iso`.

### Already on 1.0?
No need to reinstall. Run this once, then reboot:
```
curl -fsSL https://freevoid-linux.github.io/Free-Void-Linux/enable-updates.sh | sudo sh
freevoid-update
```

### Download
- **One file:** use the big button on the [download page](https://freevoid-linux.github.io/Free-Void-Linux/).
- **Here (4 parts, GitHub's 2 GB limit):** download all `.part` files and the `.sha256`, then join:
  - Linux/macOS: `cat FreeVoid-1.1-x86_64.iso.part* > FreeVoid-1.1-x86_64.iso && sha256sum -c FreeVoid-1.1-x86_64.iso.sha256`
  - Windows (Command Prompt): `copy /b FreeVoid-1.1-x86_64.iso.part1 + FreeVoid-1.1-x86_64.iso.part2 + FreeVoid-1.1-x86_64.iso.part3 + FreeVoid-1.1-x86_64.iso.part4 FreeVoid-1.1-x86_64.iso`

SHA-256: `1222a61f12ebbe6408564c6f0c88a893d413a6f77278770452447866e8bc7cf6`

⚠️ Still a test build: the installer's "Erase disk" wipes the whole drive you pick.
