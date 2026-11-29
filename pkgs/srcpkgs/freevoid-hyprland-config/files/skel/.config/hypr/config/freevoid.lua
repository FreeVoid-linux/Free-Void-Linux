-- FreeVoid additions to the Serpantinum Hyprland config.
-- Void uses runit + elogind (no systemd user services), so session services start here.
local live = io.open("/etc/freevoid-live", "r")
if live then live:close() end

-- (Live ISO tweaks for Serpantinum are applied at boot by the live medium.)

hl.on("hyprland.start", function()
    hl.exec_cmd("pgrep -x pipewire >/dev/null || pipewire")
    hl.exec_cmd("/usr/libexec/freevoid/polkit-agent")
    hl.exec_cmd("dbus-update-activation-environment --all")
    hl.exec_cmd("nm-applet --indicator")
    -- note: a command starting with "[" is parsed by Hyprland as window rules, so use test(1)
    hl.exec_cmd("test -e /etc/freevoid-live && sleep 4 && serpantinum set wallpaper random")
    hl.exec_cmd("test -e /etc/freevoid-live && sleep 3 && freevoid-installer")
end)

-- NVIDIA proprietary driver (only when it is loaded)
local nv = io.open("/proc/driver/nvidia/version", "r")
if nv then
    nv:close()
    hl.env("LIBVA_DRIVER_NAME", "nvidia")
    hl.env("__GLX_VENDOR_LIBRARY_NAME", "nvidia")
    hl.env("NVD_BACKEND", "direct")
end

-- updates come through xbps: no "Hyprland updated" / donation popups
hl.config({ ecosystem = { no_update_news = true, no_donation_nag = true } })
