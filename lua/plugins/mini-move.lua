return {
	"nvim-mini/mini.move",
	version = false,
	event = "VeryLazy",
	opts = {
		-- Default mappings changed to add 'ctrl' because of Aerospace conflict
		mappings = {
			left = "<C-M-h>",
			right = "<C-M-l>",
			down = "<C-M-j>",
			up = "<C-M-k>",
			line_left = "<C-M-h>",
			line_right = "<C-M-l>",
			line_down = "<C-M-j>",
			line_up = "<C-M-k>",
		},
		options = {
			reindent_linewise = true,
		},
	},
}
