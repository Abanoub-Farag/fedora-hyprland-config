local M = {}

function M.setup()
	-- Mouse cursor
	hl.env("XCURSOR_SIZE", "16")
	hl.env("HYPRCURSOR_SIZE", "16")

	-- GTK cursor size (GTK 2 / 3 / 4)
	hl.env("GTK_CURSOR_SIZE", "16")

	-- Desktop environment and session
	-- Required for Portal and Screen Sharing
	hl.env("XDG_CURRENT_DESKTOP", "Hyprland")
	hl.env("XDG_SESSION_TYPE", "wayland")
	hl.env("XDG_SESSION_DESKTOP", "Hyprland")

	-- GTK and Qt Wayland support
	hl.env("GDK_BACKEND", "wayland,x11,*")
	hl.env("QT_QPA_PLATFORM", "wayland;xcb")
	hl.env("QT_WAYLAND_DISABLE_WINDOWDECORATION", "1")
	hl.env("QT_AUTO_SCREEN_SCALE_FACTOR", "1")

	-- Browsers and Electron apps
	-- Discord / VS Code / Chromium
	hl.env("MOZ_ENABLE_WAYLAND", "1")
	hl.env("ELECTRON_OZONE_PLATFORM_HINT", "auto")
	hl.env("NIXOS_OZONE_WL", "1")
end

return M
