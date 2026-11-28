local apps = require("sources.app_variables")

hl.env("HYPRCURSOR_THEME", apps.cursor)
hl.env("HYPRCURSOR_SIZE", "24")
hl.env("XCURSOR_THEME", apps.cursor)
hl.env("XCURSOR_SIZE", "24")
hl.env("QT_QPA_PLATFORMTHEME", "qt6ct")
hl.env("XDG_SESSION_TYPE", "wayland")
hl.env("XDG_SESSION_DESKTOP", "Hyprland")
hl.env("XDG_CURRENT_DESKTOP", "Hyprland")
hl.env("GDK_BACKEND", "wayland,x11")
hl.env("BROWSER", "firefox")
hl.env("PYTHONHTTPSVERIFY", "1")

-- FreeVoid: NVIDIA proprietary driver (only when it is loaded)
local nv = io.open("/proc/driver/nvidia/version", "r")
if nv then
    nv:close()
    hl.env("LIBVA_DRIVER_NAME", "nvidia")
    hl.env("__GLX_VENDOR_LIBRARY_NAME", "nvidia")
    hl.env("NVD_BACKEND", "direct")
end

hl.config({
    debug = {
        disable_logs = false,
    },
})

-- FreeVoid: no "Hyprland updated" / donation popups (updates come through xbps)
hl.config({
    ecosystem = {
        no_update_news = true,
        no_donation_nag = true,
    },
})
