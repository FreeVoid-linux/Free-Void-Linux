-- FreeVoid default applications (based on Hyprland-Simple-Setup by Firstp1ck, GPL-3.0)
local home = os.getenv("HOME") or ""

return {
    terminal = "kitty",
    multiplex = "kitty",
    file_manager = "thunar",
    menu = home .. "/.config/hypr/scripts/menu_exec.sh",
    browser = "firefox",
    editor = "mousepad",
    screenshot = "hyprshot --mode",
    cursor = "Adwaita",
    color_picker = "hyprpicker --autocopy --format hex",
    calculator = "qalculate-gtk",
    wallpaper = home .. "/Pictures/Wallpapers",
    hyprscripts = home .. "/.config/hypr/scripts",
    calendar = "gnome-calendar",
    wayscripts = home .. "/.config/waybar/scripts",
    mouse = "",
}
