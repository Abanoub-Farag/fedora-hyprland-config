local M = {}

local function spawn_once(process_name, full_cmd)
    local cmd = string.format(
        "pgrep -x '%s' >/dev/null 2>&1 || (nohup %s >/dev/null 2>&1 &)",
        process_name,
        full_cmd
    )
    os.execute(cmd)
end

function M.setup()
    local home = os.getenv("HOME")

    -- Refresh environment exports on config load/reload. These operations are
    -- idempotent and do not launch desktop applications.
    os.execute(
        "dbus-update-activation-environment --systemd WAYLAND_DISPLAY XDG_CURRENT_DESKTOP HYPRLAND_INSTANCE_SIGNATURE >/dev/null 2>&1"
    )
    os.execute(
        "systemctl --user import-environment WAYLAND_DISPLAY XDG_CURRENT_DESKTOP HYPRLAND_INSTANCE_SIGNATURE >/dev/null 2>&1"
    )

    -- Hyprland emits this once per compositor session. A config reload does not
    -- replay it, which prevents duplicate wallpaper restores and service restarts.
    hl.on("hyprland.start", function()
        spawn_once("waybar", "waybar -s " .. string.format("%q", home .. "/.config/waybar/power/active.css"))
        spawn_once("dunst", "dunst")

        -- 'start' is idempotent; unlike 'restart', it won't kill the monitor on
        -- every Hyprland configuration reload.
        os.execute("systemctl --user start desktop-power-monitor.service >/dev/null 2>&1")

        local manager = home .. "/.local/bin/hyprland-wallpaper-manager"
        hl.exec_cmd(string.format("%q --restore", manager))
    end)
end

return M
