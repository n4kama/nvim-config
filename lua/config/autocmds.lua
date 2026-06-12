-- LazyVim being disabled. There is no hidden/preconfigured autocmds.

-- augroup prevents duplicate autocmds when this file is sourced multiple times.
local function augroup(name)
	return vim.api.nvim_create_augroup("nvim_" .. name, { clear = true })
end

-- Highlight yanked text
vim.api.nvim_create_autocmd("TextYankPost", {
	group = augroup("highlight_yank"),
	callback = function()
		(vim.hl or vim.highlight).on_yank()
	end,
})

-- Disable auto comment on new line
vim.api.nvim_create_autocmd("BufEnter", {
	group = augroup("disable_auto_comment"),
	callback = function()
		vim.opt_local.formatoptions:remove({ "c", "r", "o" })
	end,
})

-- Return to last edit position when opening files
vim.api.nvim_create_autocmd("BufReadPost", {
	group = augroup("return_to_last_edit"),
	callback = function()
		-- Skip special buffers (netrw, quickfix, etc.)
		if vim.bo.buftype ~= "" or vim.bo.filetype == "netrw" then
			return
		end

		-- Use vimscript method which is more reliable
		local line = vim.fn.line("'\"")
		if line > 1 then
			vim.cmd('normal! g`"')
		end
	end,
})

-- wrap and check for spell in text filetypes
vim.api.nvim_create_autocmd("FileType", {
	group = augroup("wrap_spell"),
	pattern = { "text", "plaintex", "typst", "gitcommit", "markdown" },
	callback = function()
		vim.opt_local.wrap = true
		vim.opt_local.spell = true
	end,
})

-- Auto create dir when saving a file, in case some intermediate directory does not exist
vim.api.nvim_create_autocmd({ "BufWritePre" }, {
	group = augroup("auto_create_dir"),
	callback = function(event)
		if event.match:match("^%w%w+:[\\/][\\/]") then
			return
		end
		local file = vim.uv.fs_realpath(event.match) or event.match
		vim.fn.mkdir(vim.fn.fnamemodify(file, ":p:h"), "p")
	end,
})

-- Automatically open Lazy when there are plugin updates
-- local lazy_updates_opened = false
-- vim.api.nvim_create_autocmd("User", {
--   group = augroup("lazy_updates"),
--   pattern = { "LazyCheck", "LazyLog" },
--   callback = function()
--     if lazy_updates_opened or not require("lazy.status").has_updates() then
--       return
--     end
--
--     lazy_updates_opened = true
--
--     vim.schedule(function()
--       vim.cmd("Lazy")
--     end)
--   end,
-- })

-- gX: open the URL under the cursor in a Helium private window.
vim.keymap.set({ "n", "x" }, "gX", function()
	local line = vim.api.nvim_get_current_line()
	local col = vim.api.nvim_win_get_cursor(0)[2] + 1
	-- URL under the cursor, else first URL on the line (handles [text](url))
	local url
	for s, u, e in line:gmatch("()(https?://[^%s)]+)()") do
		if col >= s and col < e then
			url = u
			break
		end
	end
	url = url or line:match("https?://[^%s)]+")
	if not url then
		vim.notify("No URL under cursor", vim.log.levels.WARN)
		return
	end
	vim.system({ "/Applications/Helium.app/Contents/MacOS/Helium", "--incognito", url }, { detach = true })
end, { desc = "Open link in a private (Helium) window/tab" })
