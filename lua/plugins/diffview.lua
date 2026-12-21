return {
	"sindrets/diffview.nvim",
	cmd = { "DiffviewOpen", "DiffviewFileHistory" },
	keys = {
		{ "<leader>gd", "<cmd>DiffviewOpen HEAD^!<cr>", desc = "Review latest commit" },
	},
	opts = {
		keymaps = {
			view = {
				{ "n", "<C-n>", "]czz", { desc = "Next change" } },
				{ "n", "<C-p>", "[czz", { desc = "Previous change" } },
			},
		},
	},
}
