## FreeVoid 1.2

The first release tested start to finish on real hardware (ASUS TUF laptop, Intel + RTX 3050):
live USB → install → NVIDIA driver → games.

### Fixed
- **The NVIDIA driver was never installed by the installer** (1.0 and 1.1).
  The installer passed a wrong path to the driver setup, so it silently did nothing.
  1.2 installs the right driver for your card during setup. On a 1.0/1.1 install, see *Updating* below.
- **Black screen with only a cursor on laptops whose screen is wired to the NVIDIA card**
  (MUX switch in dGPU mode): the live system now includes NVIDIA's GPU firmware and the open-source
  NVIDIA Vulkan driver (NVK), so the desktop works before the proprietary driver is installed.
- Intel GPU firmware is now included too.

### New
- The installer now keeps its log at `/var/log/Calamares.log` on the installed system.
- The NVIDIA setup refuses to run against an invalid target instead of failing silently.

### Updating

**Already on 1.1** — update and install the NVIDIA driver (if you have an NVIDIA card), then reboot:
```
freevoid-update
sudo freevoid-gpu-setup
sudo xbps-reconfigure -f linux-zen
```

**Still on 1.0** — turn on updates once first, then do the same as above:
```
curl -fsSL https://freevoid-linux.github.io/Free-Void-Linux/enable-updates.sh | sudo sh
freevoid-update
sudo freevoid-gpu-setup
sudo xbps-reconfigure -f linux-zen
```

Check the NVIDIA driver after rebooting with `nvidia-smi` (it should list your card).

**From now on**, keeping FreeVoid up to date is just:
```
freevoid-update
```
It updates the system, kernel, Hyprland, apps and Flatpaks (Heroic, Sober, Voidstrap).
Reboot afterwards if the kernel was updated.

### Download
- **One file:** the big button on the [download page](https://freevoid-linux.github.io/Free-Void-Linux/).
- **Here, in 4 parts** (GitHub's 2 GB limit): download all `.part` files and the `.sha256`, then join:
  - Linux/macOS: `cat FreeVoid-1.2-x86_64.iso.part* > FreeVoid-1.2-x86_64.iso && sha256sum -c FreeVoid-1.2-x86_64.iso.sha256`
  - Windows (Command Prompt): `copy /b FreeVoid-1.2-x86_64.iso.part1 + FreeVoid-1.2-x86_64.iso.part2 + FreeVoid-1.2-x86_64.iso.part3 + FreeVoid-1.2-x86_64.iso.part4 FreeVoid-1.2-x86_64.iso`

SHA-256: `8fc6609b4d9ccc54452a365d8ec7e02bcd1a95c2c59a6271f092612ed639d70b`

⚠️ Test build: the installer's "Erase disk" wipes the whole drive you pick. Use "Manual partitioning"
to install next to another system.
