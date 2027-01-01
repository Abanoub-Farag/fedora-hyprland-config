local M = {}

function M.setup()
	hl.monitor({
		output = "eDP-1",
		mode = "1920x1080@60.05",
		position = "0x0",
		scale = 1,
	})

	hl.monitor({
		output = "DP-3",
		mode = "preferred",
		position = "auto-right",
		scale = 1,
	})
    hl.monitor({
        output = "",
        mode = "preferred",
        position = "auto",
        scale = 1,
    })
end

return M
