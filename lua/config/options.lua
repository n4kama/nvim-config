-- LazyVim being disabled. There is no hidden/preconfigured options.

-- Disable neovim's default markdown styling
vim.g.markdown_recommended_style = 0

-- Enable numbers
vim.opt.number = true
vim.opt.relativenumber = true

-- Set tabs to 2 spaces
vim.opt.tabstop = 2
vim.opt.shiftwidth = 2
vim.opt.expandtab = true
vim.opt.softtabstop = 2

-- Better search
vim.opt.ignorecase = true
vim.opt.smartcase = true
vim.opt.hlsearch = false

-- Enable mouse
vim.opt.mouse = "a"

-- Enable clipboard
vim.opt.clipboard = "unnamedplus"

-- Set minimal status line
vim.opt.laststatus = 2

-- Set scrolloff
vim.opt.scrolloff = 25

-- Enable sign column
vim.opt.signcolumn = "yes"

-- Set updatetime for faster update
vim.opt.updatetime = 50

-- Set timeout for keymaps
vim.opt.timeoutlen = 1000

-- Disable backup and swap
vim.opt.backup = false
vim.opt.swapfile = false
vim.opt.writebackup = false

-- Set undofile
vim.opt.undofile = true
vim.opt.undodir = vim.fn.stdpath("data") .. "/undodir"

-- Set fold settings
vim.opt.foldmethod = "indent"
vim.opt.foldlevel = 99
vim.opt.foldenable = true

-- Set color column
vim.opt.colorcolumn = "80"

-- Set completeopt
vim.opt.completeopt = "menu,menuone,noselect"
