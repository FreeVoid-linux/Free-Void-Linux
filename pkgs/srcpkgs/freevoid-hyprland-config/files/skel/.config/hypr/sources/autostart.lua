-- FreeVoid autostart (runit/elogind: no systemd user services, so start things directly)
local apps = require("sources.app_variables")

hl.on("hyprland.start", function()
    -- audio: pipewire launches wireplumber and pipewire-pulse via /etc/pipewire/pipewire.conf.d
    hl.exec_cmd("pgrep -x pipewire >/dev/null || pipewire")
    hl.exec_cmd("/usr/libexec/freevoid/polkit-agent")
    hl.exec_cmd("dbus-update-activation-environment --all")

    hl.exec_cmd("hyprpaper")
    hl.exec_cmd("sleep 1; " .. apps.hyprscripts .. "/change_wallpaper.sh")
    hl.exec_cmd("wl-paste --watch cliphist store")
    -- no idle lock on the live ISO (it would lock the screen during installs)
    hl.exec_cmd("test -e /etc/freevoid-live || hypridle")
    hl.exec_cmd("hyprctl setcursor " .. apps.cursor .. " 24")
    hl.exec_cmd("waybar")
    hl.exec_cmd("swaync")
    hl.exec_cmd("nm-applet --indicator")

    -- Live ISO only: start the installer (the file exists only on the live medium)
    -- note: a command starting with "[" is parsed by Hyprland as window rules, so use test(1)
    hl.exec_cmd("test -e /etc/freevoid-live && sleep 2 && freevoid-installer")
end)
