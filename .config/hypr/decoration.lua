local M = {}

local function read_border_colors()
	local state = os.getenv("XDG_STATE_HOME") or (os.getenv("HOME") .. "/.local/state")
	local file = io.open(state .. "/desktop-theme/hyprland-colors.env", "r")
	local colors = {}
	if file then
		for line in file:lines() do
			local key, value = line:match("^(%u[%u_]+)=([%x]+)$")
			if key and value and #value == 8 then
				colors[key] = "rgba(" .. value .. ")"
			end
		end
		file:close()
	end
	return colors.ACTIVE_BORDER or "rgba(45475aff)", colors.INACTIVE_BORDER or "rgba(181825aa)"
end

function M.setup()
	local active_border, inactive_border = "rgba(75dbe7cc)", "rgba(36546b88)"
	hl.config({
		general = {
			gaps_in = 3,
			gaps_out = 5,
			border_size = 1,

			col = {
				active_border = active_border,
				inactive_border = inactive_border,
			},

			resize_on_border = true,
			layout = "dwindle",
		},

		decoration = {
			rounding = 14,
			rounding_power = 2,

			dim_inactive = true,
			dim_strength = 0.08,
		},

		animations = {
			enabled = false,
		},

		misc = {
			disable_hyprland_logo = true,
			disable_splash_rendering = true,
			force_default_wallpaper = 0,
		},
	})

	hl.curve("fluentDecel", { type = "bezier", points = { { 0.05, 0.9 }, { 0.1, 1.0 } } })
	hl.curve("easeOutQuint", { type = "bezier", points = { { 0.22, 1.0 }, { 0.36, 1.0 } } })
	hl.curve("overshot", { type = "bezier", points = { { 0.05, 0.9 }, { 0.1, 1.05 } } })
	hl.curve("smoothOut", { type = "bezier", points = { { 0.36, 0.0 }, { 0.66, -0.56 } } })

	hl.animation({ leaf = "windows", enabled = true, speed = 5, bezier = "fluentDecel", style = "slide" })
	hl.animation({ leaf = "windowsIn", enabled = true, speed = 4.5, bezier = "fluentDecel", style = "popin 96%" })
	hl.animation({ leaf = "windowsOut", enabled = true, speed = 3.8, bezier = "smoothOut", style = "popin 96%" })
	hl.animation({ leaf = "windowsMove", enabled = true, speed = 4.5, bezier = "fluentDecel", style = "slide" })

	hl.animation({ leaf = "layersIn", enabled = true, speed = 4, bezier = "fluentDecel", style = "popin 96%" })
	hl.animation({ leaf = "layersOut", enabled = true, speed = 3, bezier = "easeOutQuint", style = "fade" })

	hl.animation({ leaf = "border", enabled = true, speed = 5, bezier = "fluentDecel" })
	hl.animation({ leaf = "fade", enabled = true, speed = 4, bezier = "fluentDecel" })
	hl.animation({ leaf = "fadeDim", enabled = true, speed = 4, bezier = "fluentDecel" })
	hl.animation({ leaf = "fadeShadow", enabled = true, speed = 4, bezier = "fluentDecel" })

	hl.animation({ leaf = "workspaces", enabled = true, speed = 5, bezier = "fluentDecel", style = "slidefade 10%" })
	hl.animation({
		leaf = "specialWorkspace",
		enabled = true,
		speed = 4.5,
		bezier = "fluentDecel",
		style = "slidefadevert -8%",
	})
end

return M
