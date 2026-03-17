-- Catppuccin (Pastel theme)
return {
  "catppuccin/nvim",
  name = "catppuccin",
  lazy = false, -- Load immediately at startup to ensure colorscheme is available
  opts = {
    -- https://github.com/catppuccin/nvim?tab=readme-ov-file#configuration
    flavour = "mocha",
    show_end_of_buffer = true,
    term_colors = true,
    auto_integrations = true,
  },
  config = function(_, opts)
    require("catppuccin").setup(opts)
    -- Load colorscheme immediately after setup
    vim.cmd.colorscheme "catppuccin"
  end,
}
