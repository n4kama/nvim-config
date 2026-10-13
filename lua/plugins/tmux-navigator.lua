-- Seamless C-h/j/k/l between Neovim splits and the surrounding multiplexer.
-- Inside herdr ($HERDR_PANE_ID set), a split edge hands focus to the
-- neighbouring herdr pane; otherwise vim-tmux-navigator handles tmux, or plain
-- wincmd outside any multiplexer.
local function navigate(wincmd, dir)
  local pane = vim.env.HERDR_PANE_ID
  if not pane or pane == "" then
    vim.cmd("TmuxNavigate" .. dir:sub(1, 1):upper() .. dir:sub(2))
    return
  end
  local win = vim.api.nvim_get_current_win()
  vim.cmd("wincmd " .. wincmd)
  if vim.api.nvim_get_current_win() == win then
    local herdr = vim.env.HERDR_BIN_PATH
    if not herdr or herdr == "" then
      herdr = "herdr"
    end
    vim.fn.system({ herdr, "pane", "focus", "--direction", dir, "--pane", pane })
  end
end

return {
  "christoomey/vim-tmux-navigator",
  cmd = {
    "TmuxNavigateLeft",
    "TmuxNavigateDown",
    "TmuxNavigateUp",
    "TmuxNavigateRight",
    "TmuxNavigatePrevious",
    "TmuxNavigatorProcessList",
  },
  init = function()
    vim.g.tmux_navigator_no_mappings = 1
  end,
  keys = {
    { "<c-h>", function() navigate("h", "left") end, desc = "Navigate Left" },
    { "<c-j>", function() navigate("j", "down") end, desc = "Navigate Down" },
    { "<c-k>", function() navigate("k", "up") end, desc = "Navigate Up" },
    { "<c-l>", function() navigate("l", "right") end, desc = "Navigate Right" },
    { "<c-\\>", "<cmd><C-U>TmuxNavigatePrevious<cr>", desc = "Tmux Navigate Previous" },
  },
}
