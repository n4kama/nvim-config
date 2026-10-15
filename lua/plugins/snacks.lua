return {
  "folke/snacks.nvim",
  lazy = false, -- Should *not* be lazy loaded.
  priority = 1000,
  keys = {
    { "<leader>e", function() Snacks.explorer() end, desc = "File Explorer" },
  },
  init = function()
    -- Open the explorer on the left at startup (dashboard case), unfocused.
    vim.api.nvim_create_autocmd("VimEnter", {
      callback = function()
        if vim.fn.argc() == 0 then
          vim.schedule(function()
            Snacks.explorer({ focus = false })
          end)
        end
      end,
    })
  end,
  opts = {
    explorer = { enabled = true },
    picker = {
      enabled = true,
      sources = {
        explorer = { hidden = true },
      },
    },
    indent = { enabled = true },
    dashboard = {
      enable = true,
      formats = {
        key = function (item)
          return { { "[", hl = "special" }, { item.key, hl = "key" }, { "]", hl = "special" } }
        end,
      },
      sections = {
        { section = "terminal", cmd = "echo 'Hello World!' | cowsay", hl = "header", padding = 1, indent = 8 },
        { title = "Recent Files (global)", padding = 1 },
        { section = "recent_files", limit = 8, padding = 1 },
        { title = "Recent Files", file = vim.fn.fnamemodify(".", ":~"), padding = 1 },
        { section = "recent_files", cwd = true, limit = 8, padding = 1 },
        { title = "Projects", padding = 1 },
        { section = "projects", padding = 1 },
        { title = "Bookmarks", padding = 1 },
        { section = "keys" },
      },
    }
  }
}
