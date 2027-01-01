local M = {}

function M.setup()
	hl.window_rule({
		name = "suppress-maximize-events",
		match = { class = ".*" },
		suppress_event = "maximize",
	})

	hl.window_rule({
		name = "fix-xwayland-drags",
		match = {
			class = "^$",
			title = "^$",
			xwayland = true,
			float = true,
			fullscreen = false,
			pin = false,
		},
		no_focus = true,
	})

	hl.window_rule({
		name = "move-hyprland-run",
		match = { class = "hyprland-run" },
		move = "20 monitor_h-120",
		float = true,
	})

	hl.window_rule({
		name = "floating-dialogs",
		match = { title = "(Open File|Save File|File Upload|Choose Files)" },
		float = true,
	})

	hl.window_rule({
		name = "pip-windows",
		match = { title = "Picture-in-Picture" },
		float = true,
		pin = true,
	})
end

return M
