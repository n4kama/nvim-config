-- Set leader key to SPACE
-- (needs to be set before lazy.nvim is loaded when *not* using LazyVim)
vim.g.mapleader = " "

-- bootstrap lazy.nvim plugin manager
-- LazyVim default configurations are disabled
-- for learning purposes.
require("config.lazy")

-- As LazyVim is not being used,
-- we need to load and configure everything ourselves
require("config.options")
require("config.keymaps")
require("config.autocmds")
