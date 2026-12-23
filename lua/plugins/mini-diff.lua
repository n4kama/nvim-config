return {
	"nvim-mini/mini.diff",
	version = false,
	event = "VeryLazy",
	keys = {
		{ "<leader>go", function() require("mini.diff").toggle_overlay(0) end, desc = "Toggle diff overlay" },
	},
	opts = {},
}
