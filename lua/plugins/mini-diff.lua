-- Show or hide the overlay, and remember the choice for this buffer
local function toggle_overlay()
	local diff = require("mini.diff")
	if not diff.get_buf_data(0) then
		return -- no diff in this buffer (dashboard, help, unnamed...)
	end
	diff.toggle_overlay(0)
	vim.b.diff_overlay_hidden = not diff.get_buf_data(0).overlay
end

local function goto_change(direction)
	return function()
		local diff = require("mini.diff")
		if diff.get_buf_data(0) then
			diff.goto_hunk(direction)
		end
	end
end

return {
	"nvim-mini/mini.diff",
	version = false,
	event = "VeryLazy",
	keys = {
		{ "<leader>go", toggle_overlay, desc = "Toggle diff overlay" },
		-- Same keys as in diffview
		{ "<C-n>", goto_change("next"), desc = "Next change" },
		{ "<C-p>", goto_change("prev"), desc = "Previous change" },
	},
	opts = {},
	config = function(_, opts)
		local diff = require("mini.diff")

		-- mini.diff has no option to start with the overlay shown
		vim.api.nvim_create_autocmd("User", {
			group = vim.api.nvim_create_augroup("nvim_diff_overlay", { clear = true }),
			pattern = "MiniDiffUpdated",
			callback = function(event)
				local data = diff.get_buf_data(event.buf)
				if data and not data.overlay and not vim.b[event.buf].diff_overlay_hidden then
					diff.toggle_overlay(event.buf)
				end
			end,
		})

		diff.setup(opts)
	end,
}
