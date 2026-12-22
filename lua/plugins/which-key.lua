-- Which-key configuration for better keybinding documentation
return {
	"folke/which-key.nvim",
	event = "VeryLazy",
	opts = {
		-- Document existing keybindings
		spec = {
			{ "<leader>f", group = "file", icon = " " },
			{ "<leader>g", group = "git", icon = " " },
			{ "<leader>o", group = "OpenCode", icon = " ", mode = { "n", "x" } },
			{ "<leader>s", group = "search/surround", icon = " " },
		},
	},
	keys = {
		{
			"<leader>?",
			function()
				require("which-key").show({ global = false })
			end,
			desc = "Buffer Local Keymaps (which-key)",
		},
	},
}
