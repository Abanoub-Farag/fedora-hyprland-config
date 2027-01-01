local M = {}

function M.setup()
	hl.config({
		dwindle = {
			preserve_split = true,
			force_split = 2,
		},
		master = {
			new_status = "master",
		},
		scrolling = {
			fullscreen_on_one_column = true,
		},
	})

end

return M
