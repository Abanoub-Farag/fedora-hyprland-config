local M = {}
local layer_rules = {}

local function write_atomic(path, content)
    local temporary = path .. ".tmp"
    local file, err = io.open(temporary, "w")
    if not file then
        return false, err
    end

    local ok, write_err = file:write(content)
    if not ok then
        file:close()
        os.remove(temporary)
        return false, write_err
    end

    local closed, close_err = file:close()
    if not closed then
        os.remove(temporary)
        return false, close_err
    end

    local renamed, rename_err = os.rename(temporary, path)
    if not renamed then
        os.remove(temporary)
        return false, rename_err
    end

    return true
end

local function apply_gtk_profile(profile)
    local home = os.getenv("HOME")
    local paths = {
        home .. "/.config/gtk-3.0/active-profile.css",
        home .. "/.config/gtk-4.0/active-profile.css",
    }

    local all_ok = true
    for _, path in ipairs(paths) do
        local ok, err = write_atomic(path, '@import "profiles/' .. profile .. '.css";\n')
        if not ok then
            all_ok = false
            io.stderr:write("[DesktopPower] GTK profile update failed for " .. path .. ": " .. tostring(err) .. "\n")
        end
    end
    return all_ok
end

local function read_effective_profile()
    local home = os.getenv("HOME")
    local file = io.open(home .. "/.local/state/desktop-profile/effective", "r")
    if not file then
        return nil
    end
    local profile = file:read("*l")
    file:close()
    if profile == "ac" or profile == "battery" then
        return profile
    end
    return nil
end

function M.setup()
    -- Layer surfaces (Waybar, Wofi and Dunst) need their own blur rules.
    -- Keep the transparent margins clear and blur the visible glass panels.
    layer_rules.waybar = hl.layer_rule({
        name = "desktop-profile-waybar-blur",
        enabled = false,
        match = { namespace = "^waybar$" },
        blur = true,
        blur_popups = true,
        ignore_alpha = 0.12,
    })

    layer_rules.wofi = hl.layer_rule({
        name = "desktop-profile-wofi-blur",
        enabled = false,
        match = { namespace = "^wofi$" },
        blur = true,
        blur_popups = true,
        ignore_alpha = 0.08,
    })

    layer_rules.dunst = hl.layer_rule({
        name = "desktop-profile-dunst-blur",
        enabled = false,
        match = { namespace = "^(notifications|dunst|Dunst)$" },
        blur = true,
        blur_popups = true,
        ignore_alpha = 0.08,
    })

    _G.DesktopPower = M

    -- Hyprland reload recreates layer-rule handles. Restore the last applied
    -- profile here instead of waiting for a physical power-source transition.
    local previous_profile = read_effective_profile()
    if previous_profile then
        M.apply(previous_profile)
    end
end

function M.apply(profile)
    if profile ~= "ac" and profile ~= "battery" then
        error("DesktopPower.apply expects 'ac' or 'battery'")
    end

    local full_effects = profile == "ac"
    apply_gtk_profile(profile)

    hl.config({
        animations = {
            enabled = full_effects,
        },
        decoration = {
            blur = {
                enabled = full_effects,
                -- Moderate glass blur tuned as a starting point for Intel UHD 630.
                -- Increase size/passes only after checking frame pacing and thermals.
                size = full_effects and 4 or 2,
                passes = full_effects and 2 or 1,
                new_optimizations = true,
                ignore_opacity = true,
                xray = true,
                special = false,
                brightness = 0.96,
                contrast = 1.02,
                noise = 0.0117,
                vibrancy = 0.20,
                vibrancy_darkness = 0.12,
            },
            shadow = {
                enabled = full_effects,
                range = full_effects and 10 or 4,
                render_power = 3,
                color = "rgba(00000066)",
            },
        },
    })

    for _, rule in pairs(layer_rules) do
        rule:set_enabled(full_effects)
    end

    return "desktop-profile:" .. profile
end

return M
