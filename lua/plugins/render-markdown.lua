return {
	"MeanderingProgrammer/render-markdown.nvim",
	dependencies = {
		"nvim-treesitter/nvim-treesitter",
		"nvim-tree/nvim-web-devicons",
	},
	ft = { "markdown", "markdown_inline", "yaml", "latex" },
	keys = {
		{ "<leader>mr", "<cmd>RenderMarkdown toggle<CR>", desc = "Toggle Markdown Render" },
		{ "<leader>mp", "<cmd>RenderMarkdown preview<CR>", desc = "Preview Markdown Render" },
	},
	opts = {
		completions = {
			lsp = { enabled = true },
		},
	},
}

