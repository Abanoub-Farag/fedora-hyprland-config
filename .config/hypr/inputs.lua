local M = {}

function M.setup()
	hl.config({
		dwindle = {
			preserve_split = true,
		},
		master = {
			new_status = "master",
		},
		scrolling = {
			fullscreen_on_one_column = true,
		},
		input = {
			kb_layout = "us,eg",
			kb_variant = "",
			kb_model = "",
			kb_options = "grp:caps_toggle",
			kb_rules = "",
			repeat_rate = 50,
			repeat_delay = 250,

			follow_mouse = 1,

			sensitivity = -0.1,

			touchpad = {
				natural_scroll = true,
				disable_while_typing = true,
				scroll_factor = 0.3,
			},
		},
		gestures = {
			workspace_swipe_use_r = true,
			workspace_swipe_invert = true,
			workspace_swipe_distance = 300,
		},
	})
	hl.gesture({
		fingers = 3,
		direction = "horizontal",
		action = "workspace",
	})
	hl.device({
		name = "dell091a:00-0488:121f-touchpad",
		sensitivity = 0.1,
	})
end

return M
