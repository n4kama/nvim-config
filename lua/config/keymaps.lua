-- LazyVim being disabled. There is no hidden/preconfigured keymaps.

-- The philosophy behind my keymaps is to be as minimal as possible
-- Always prefer built-in keymaps if possible
-- This approach allows a better understanding of neovim

-- Window navigation (nvim splits, tmux and herdr panes) handled by
-- plugins/tmux-navigator.lua

-- Plugin keymaps are defined in their respective configuration files
-- See plugins/ for more details

-- Quick escape from insert mode
vim.keymap.set("i", "jj", "<Esc>", { desc = "Escape insert mode" })

-- Save file
vim.keymap.set("n", "<C-s>", "<cmd>w<CR>", { desc = "Save file", remap = false })

-- Quit neovim
vim.keymap.set("n", "<leader>q", "<cmd>q<CR>", { desc = "Quit neovim", remap = false })

-- Move lines up/down
vim.keymap.set("n", "<A-j>", "<cmd>m .+1<CR>==", { desc = "Move line down" })
vim.keymap.set("n", "<A-k>", "<cmd>m .-2<CR>==", { desc = "Move line up" })

-- Navigate buffers
vim.keymap.set("n", "<Tab>", "<cmd>bnext<CR>", { desc = "Next buffer" })
vim.keymap.set("n", "<S-Tab>", "<cmd>bprevious<CR>", { desc = "Previous buffer" })
vim.keymap.set("n", "<leader>bd", "<cmd>bd<CR>", { desc = "Close buffer" })
