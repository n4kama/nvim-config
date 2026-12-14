-- Telescope (Find, Filter, Preview, Pick)
return {
	"nvim-telescope/telescope.nvim",
	version = false,
	dependencies = {
		"nvim-lua/plenary.nvim",
		{ "nvim-telescope/telescope-fzf-native.nvim", build = "make" },
		"nvim-tree/nvim-web-devicons",
	},
	keys = {
		-- (shorter) shortcuts
		{ "<leader>/", "<cmd>Telescope current_buffer_fuzzy_find<cr>", desc = "Search string in buffer", mode = "n" },
		-- find
		{ "<leader>fb", "<cmd>Telescope buffers<cr>", desc = "Find buffers", mode = "n" },
		{
			"<leader>ff",
			function()
				require("telescope.builtin").find_files({
					hidden = true,
					no_ignore = true,
					file_ignore_patterns = { "%.DS_Store" },
				})
			end,
			desc = "Find files",
			mode = "n",
		},
		{ "<leader>fr", "<cmd>Telescope oldfiles<cr>", desc = "Find recent files", mode = "n" },
		-- git
		{ "<leader>gc", "<cmd>Telescope git_commits<CR>", desc = "Commits" },
		{ "<leader>gs", "<cmd>Telescope git_status<CR>", desc = "Status" },
		-- search
		{ "<leader>sc", "<cmd>Telescope commands<cr>", desc = "Search commands", mode = "n" },
		{ "<leader>sk", "<cmd>Telescope keymaps<cr>", desc = "Search keymaps" },
		{ "<leader>sm", "<cmd>Telescope man_pages<cr>", desc = "Search Man Pages" },
		{ "<leader>so", "<cmd>Telescope vim_options<cr>", desc = "Search options" },
		{
			"<leader>ss",
			function()
				require("telescope.builtin").live_grep({ hidden = true, glob_pattern = "!.git" })
			end,
			desc = "Search string (ripgrep)",
			mode = "n",
		},
		{ "<leader>sS", "<cmd>Telescope current_buffer_fuzzy_find<cr>", desc = "Search string in buffer", mode = "n" },
	},
}
