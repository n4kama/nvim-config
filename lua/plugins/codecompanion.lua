return {
  "olimorris/codecompanion.nvim",
  tag = "v19.27.0",
  dependencies = { "nvim-lua/plenary.nvim" },
  cmd = { "CodeCompanionChat", "CodeCompanionActions" },
  keys = {
    {
      "<leader>oe",
      function() require("config.opencode").selection("plan") end,
      mode = "x",
      desc = "Explain selection in project context",
    },
    {
      "<leader>of",
      function() require("config.opencode").selection("build") end,
      mode = "x",
      desc = "Request a fix/change to selection",
    },
    { "<leader>oc", "<cmd>CodeCompanionChat toggle<cr>", desc = "Toggle OpenCode chat" },
  },
  config = function() require("config.opencode").setup() end,
}
