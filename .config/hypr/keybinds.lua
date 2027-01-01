local M = {}

function M.setup()
	local mainMod = "SUPER"
	local terminal = "ghostty"
	local fileManager = "dolphin"

	hl.bind(mainMod .. " + T", hl.dsp.exec_cmd(terminal))
	hl.bind(mainMod .. " + Q", hl.dsp.window.close())
	hl.bind(mainMod .. " + SHIFT + P", hl.dsp.exec_cmd("poweroff"))
	hl.bind(mainMod .. " + SHIFT + R", hl.dsp.exec_cmd("reboot"))
	hl.bind(
		mainMod .. " + SHIFT + S",
		hl.dsp.exec_cmd(os.getenv("HOME") .. "/.config/hypr/scripts/screenshot.sh clipboard")
	)
	hl.bind(mainMod .. " + SHIFT + L", hl.dsp.exec_cmd("hyprlock"))
	hl.bind("Print", hl.dsp.exec_cmd(os.getenv("HOME") .. "/.config/hypr/scripts/screenshot.sh save"))

	hl.bind(mainMod .. " + E", hl.dsp.exec_cmd(fileManager))
	hl.bind(mainMod .. " + SPACE", hl.dsp.exec_cmd("wofi --show drun"))
	hl.bind(mainMod .. " + V", hl.dsp.window.float({ action = "toggle" }))
	hl.bind(mainMod .. " + P", hl.dsp.window.pseudo())
	hl.bind(mainMod .. " + J", hl.dsp.layout("togglesplit"))
	hl.bind(mainMod .. " + F", hl.dsp.window.fullscreen({ action = "toggle", mode = "fullscreen" }))

	hl.bind(mainMod .. " + W", hl.dsp.exec_cmd("/home/abanoub/.config/hypr/scripts/wallpaper-picker.sh"))

	hl.bind(mainMod .. " + left", hl.dsp.focus({ direction = "left" }))
	hl.bind(mainMod .. " + right", hl.dsp.focus({ direction = "right" }))
	hl.bind(mainMod .. " + up", hl.dsp.focus({ direction = "up" }))
	hl.bind(mainMod .. " + down", hl.dsp.focus({ direction = "down" }))

	hl.bind(mainMod .. " + F5", hl.dsp.exec_cmd("/home/abanoub/.config/hypr/scripts/power-profile.sh power-saver"))

	hl.bind(mainMod .. " + F6", hl.dsp.exec_cmd("/home/abanoub/.config/hypr/scripts/power-profile.sh balanced"))

	hl.bind(mainMod .. " + F7", hl.dsp.exec_cmd("/home/abanoub/.config/hypr/scripts/power-profile.sh performance"))

	-- Visual effects profile (independent from TLP CPU power profile).
	hl.bind(mainMod .. " + SHIFT + F8", hl.dsp.exec_cmd("desktop-profile cycle"))
	hl.bind(mainMod .. " + SHIFT + F9", hl.dsp.exec_cmd("desktop-profile auto"))

	for i = 1, 8 do
		hl.bind(mainMod .. " + " .. i, hl.dsp.focus({ workspace = i }))
		hl.bind(mainMod .. " + SHIFT + " .. i, hl.dsp.window.move({ workspace = i }))
	end

	hl.bind(mainMod .. " + grave", hl.dsp.focus({ workspace = 9 }))
	hl.bind(mainMod .. " + SHIFT + grave", hl.dsp.window.move({ workspace = 9 }))

	hl.bind(mainMod .. " + S", hl.dsp.workspace.toggle_special("magic"))
	hl.bind(mainMod .. " + SHIFT + K", hl.dsp.window.move({ workspace = "special:magic" }))

	hl.bind(mainMod .. " + mouse_down", hl.dsp.focus({ workspace = "e+1" }))
	hl.bind(mainMod .. " + mouse_up", hl.dsp.focus({ workspace = "e-1" }))

	hl.bind(mainMod .. " + mouse:272", hl.dsp.window.drag(), { mouse = true })
	hl.bind(mainMod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })

	hl.bind(
		"XF86AudioRaiseVolume",
		hl.dsp.exec_cmd("wpctl set-volume -l 1.25 @DEFAULT_AUDIO_SINK@ 5%+"),
		{ locked = true, repeating = true }
	)
	hl.bind(
		"XF86AudioLowerVolume",
		hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"),
		{ locked = true, repeating = true }
	)
	hl.bind("XF86AudioMute", hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"), { locked = true })
	hl.bind("XF86AudioMicMute", hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle"), { locked = true })
	hl.bind(
		"XF86MonBrightnessUp",
		hl.dsp.exec_cmd("brightnessctl -e4 -n2 set 5%+"),
		{ locked = true, repeating = true }
	)
	hl.bind(
		"XF86MonBrightnessDown",
		hl.dsp.exec_cmd("brightnessctl -e4 -n2 set 5%-"),
		{ locked = true, repeating = true }
	)

	hl.bind("XF86AudioNext", hl.dsp.exec_cmd("playerctl next"), { locked = true })
	hl.bind("XF86AudioPause", hl.dsp.exec_cmd("playerctl pause"), { locked = true })
	hl.bind("XF86AudioPlay", hl.dsp.exec_cmd("playerctl play"), { locked = true })
	hl.bind("XF86AudioPrev", hl.dsp.exec_cmd("playerctl previous"), { locked = true })
end

return M
