-- Treesitter (parser generator for syntax highlighting)
-- Inspired from https://www.josean.com/posts/nvim-treesitter-and-textobjects

-- FIXME
-- TEMPORARLY NOT WORKING: tree-sitter cli needs to be >= 0.26.1 but Nix has yet to update it.
-- TEMPORARLY NOT WORKING: Wait for it to be updated and then fix this plugin configuration as it is not working right now...

return {
  "nvim-treesitter/nvim-treesitter",
  version = false,
  lazy = false, -- per the docs, the plugin does not support lazy loading
  build = ':TSUpdate',
  event = { "BufReadPre", "BufReadPost", "BufNewFile" },
  opts = {
    highlight = { enable = true },
    indent = { enable = true },
    ensure_installed = {
      "bash",
      "c",
      "caddy",
      "cpp",
      "go",
      "html",
      "jinja",
      "json",
      "just",
      "latex",
      "lua",
      "markdown",
      "nix",
      "python",
      "terraform",
      "toml",
      "vim",
      "vimdoc",
    },

    -- Incremental selection based on named nodes from the grammar
    incremental_selection = {
      enable = true,
      keymaps = {
        -- FIXME: C-space is already used by tmux so change it.
        init_selection = "<C-space>",
        node_incremental = "<C-space>",
        scope_incremental = false,
        node_decremental = "<bs>",
      },
    },

    -- Install parsers synchronously (only applied to `ensure_installed`)
    sync_install = false,

    -- Automatically install missing parsers when entering buffer
    auto_install = true,

    -- List of parsers to ignore installing (or "all")
    ignore_install = {},
  },
}
