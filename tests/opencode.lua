-- Run from the repository root: nvim --headless -u NONE -i NONE -l tests/opencode.lua
vim.opt.rtp:prepend(vim.fn.getcwd())
local plugins = vim.env.OPENCODE_TEST_PLUGINS or (vim.fn.stdpath("data") .. "/lazy")
vim.opt.rtp:append(plugins .. "/plenary.nvim")
vim.opt.rtp:append(plugins .. "/codecompanion.nvim")
vim.cmd("runtime plugin/codecompanion.lua")
require("config.opencode").setup()

for _, splitright in ipairs({ false, true }) do
  vim.o.splitright = splitright
  local code = vim.api.nvim_get_current_win()
  vim.cmd("topleft vnew")
  local explorer = vim.api.nvim_get_current_win()
  local chat = require("codecompanion.interactions.shared.ui").open(
    vim.api.nvim_create_buf(false, true), require("codecompanion.config").display.chat.window)
  assert(vim.deep_equal(vim.fn.winlayout(), {
    "row", { { "leaf", explorer }, { "leaf", code }, { "leaf", chat } },
  }), "Chat must open to the right of the code, not to the left of the explorer")
  assert(vim.o.splitright == splitright, "Chat placement must not change global split preferences")
  vim.api.nvim_win_close(chat, true)
  vim.api.nvim_win_close(explorer, true)
end
vim.o.splitright = false

local original_cwd = vim.fn.getcwd()
local root = vim.fn.tempname() .. " open project"
vim.fn.mkdir(root .. "/.git", "p")
vim.fn.mkdir(root .. "/src", "p")
local path = root .. "/src/example.lua"
vim.fn.writefile({ "local value = 1", "return value" }, path)
vim.cmd.edit(vim.fn.fnameescape(path))
vim.bo.filetype = "lua"

local processes, prompts, responses, notices = {}, {}, {}, {}
local behavior = {}
local system, executable = vim.system, vim.fn.executable
vim.notify = function(message) table.insert(notices, message) end
vim.fn.executable = function(name) return name == "opencode-acp" and 1 or executable(name) end
vim.system = function(command, opts, on_exit)
  if command[1] ~= "opencode-acp" then return system(command, opts, on_exit) end
  assert(vim.deep_equal(command, { "opencode-acp" }))
  local process = vim.tbl_extend("force", { cwd = opts.cwd, mode = "build" }, behavior)
  table.insert(processes, process)
  if process.fail then
    vim.schedule(function()
      opts.stderr(nil, "Cannot start OpenCode in the container")
      on_exit({ code = 1, signal = 0 })
    end)
    return { write = function() end, kill = function() end }
  end
  local function deliver(message)
    opts.stdout(nil, vim.json.encode(message) .. "\n")
  end
  local function options()
    return { { id = "mode", category = "mode", type = "select", name = "Mode",
      currentValue = process.mode, options = {
        { value = "plan", name = "Plan" }, { value = "build", name = "Build" },
      } } }
  end
  return {
    kill = function() on_exit({ code = 0, signal = 15 }) end,
    write = function(_, data)
      local message = vim.json.decode(data)
      if not message.method then
        table.insert(responses, message)
        return
      end
      local result = {}
      if message.method == "initialize" then
        local capabilities = message.params.clientCapabilities
        assert(capabilities.fs.readTextFile == false and capabilities.fs.writeTextFile == false)
        assert(capabilities.terminal == false)
        result = { protocolVersion = 1, agentCapabilities = { loadSession = true }, authMethods = {} }
      elseif message.method == "session/new" then
        process.session = "test-" .. #processes
        assert(message.params.cwd == process.cwd)
        result = { sessionId = process.session, configOptions = options() }
      elseif message.method == "session/set_config_option" then
        if process.hold_mode then
          process.held = process.held or {}
          table.insert(process.held, function(fail)
            local response = { jsonrpc = "2.0", id = message.id }
            if fail then
              response.error = { code = -32602, message = "Delayed refusal" }
            else
              process.mode = message.params.value
              response.result = { configOptions = options() }
            end
            deliver(response)
          end)
          return
        end
        if process.reject_mode then
          deliver({ jsonrpc = "2.0", id = message.id, error = { code = -32602, message = "Mode refused" } })
        else
          vim.defer_fn(function()
            process.mode = message.params.value
            deliver({ jsonrpc = "2.0", id = message.id, result = { configOptions = options() } })
          end, process.delay or 0)
        end
        return
      elseif message.method == "session/prompt" then
        table.insert(prompts, { params = message.params, mode = process.mode })
        deliver({ jsonrpc = "2.0", method = "session/update", params = {
          sessionId = process.session,
          update = { sessionUpdate = "agent_message_chunk", content = { type = "text", text = "Test response." } },
        } })
        result = { stopReason = "end_turn" }
      elseif message.method == "session/list" or message.method == "session/load" then
        assert(message.params.cwd == process.cwd)
        process.checked_cwd = true
      end
      if message.id then deliver({ jsonrpc = "2.0", id = message.id, result = result }) end
    end,
  }
end

local function select_code(keys)
  vim.api.nvim_set_current_buf(vim.fn.bufnr(path))
  vim.cmd.normal({ args = { keys or "ggVj" }, bang = true })
end
local function wait_for(predicate)
  assert(vim.wait(5000, predicate, 10), "Timed out waiting for fake ACP agent")
end
local opencode = require("config.opencode")
select_code()
vim.api.nvim_buf_set_lines(0, 0, 1, false, { "local value = 2" })
local explanation = assert(opencode.selection("plan"))
wait_for(function() return #prompts == 1 and explanation.current_request == nil end)
assert(processes[1].cwd == root and vim.fn.getcwd() == original_cwd)
assert(prompts[1].mode == "plan")
local text = vim.json.encode(prompts[1].params.prompt)
assert(text:find("local value = 2", 1, true) and text:find("return value", 1, true))
assert(text:find(path, 1, true) and text:find("lines 1-2", 1, true))
assert(text:find("callers", 1, true) and text:find("Do not modify", 1, true))

local connection = explanation.acp_connection
for _, method in ipairs({ "fs/read_text_file", "fs/write_text_file", "terminal/create" }) do
  connection:handle_incoming_request_or_notification({ id = 500, method = method,
    params = { sessionId = connection.session_id, path = path, content = "must not be written" } })
  assert(responses[#responses].error.code == -32601)
end
assert(vim.fn.readfile(path)[1] == "local value = 1")
vim.cmd.lcd(vim.fn.fnameescape(root .. "/src"))
local checked = false
require("codecompanion.utils.async").sync(function()
  connection:send_rpc_request("session/list", { cwd = "wrong" })
  connection:send_rpc_request("session/load", { cwd = "wrong", sessionId = connection.session_id })
  checked = true
end)()
wait_for(function() return checked end)
assert(processes[1].checked_cwd)

select_code()
assert(opencode.selection("build") == nil)
assert(notices[#notices]:find("Save modified", 1, true))
vim.cmd.normal({ args = { vim.keycode("<Esc>") }, bang = true })
vim.cmd.write()
select_code("gg0v4l")
behavior = { mode = "plan", delay = 150 }
local change = assert(opencode.selection("build"))
wait_for(function() return change.acp_connection and change.acp_connection.session_id ~= nil end)
assert(#prompts == 1, "A change request must remain a draft")
local draft = table.concat(vim.api.nvim_buf_get_lines(change.bufnr, 0, -1, false), "\n")
assert(draft:find("Requested change:", 1, true))
assert(draft:find("local", 1, true) and not draft:find("value = 2", 1, true))
vim.api.nvim_buf_set_lines(change.bufnr, -1, -1, false, { "Rename value to count and update references." })
vim.api.nvim_buf_set_lines(vim.fn.bufnr(path), 0, 1, false, { "local value = 3" })
change:submit()
assert(#prompts == 1 and change.current_request == nil, "Unsaved edits after opening the draft must block submission")
vim.api.nvim_buf_call(vim.fn.bufnr(path), function() vim.cmd.write() end)
change:submit()
assert(#prompts == 1, "Do not send before the delayed mode change is confirmed")
wait_for(function() return #prompts == 2 and change.current_request == nil end)
assert(prompts[2].mode == "build" and processes[2].cwd == root)
assert(vim.json.encode(prompts[2].params.prompt):find("Rename value", 1, true))
vim.api.nvim_buf_set_lines(change.bufnr, -1, -1, false, { "Explain the resulting change." })
vim.api.nvim_buf_set_lines(vim.fn.bufnr(path), 0, 1, false, { "local value = 4" })
change:submit()
assert(#prompts == 2 and change.current_request == nil, "Unsaved edits must also block follow-ups")
vim.api.nvim_buf_call(vim.fn.bufnr(path), function() vim.cmd.write() end)
change:submit()
wait_for(function() return #prompts == 3 and change.current_request == nil end)
assert(prompts[3].params.sessionId == prompts[2].params.sessionId)

behavior = { reject_mode = true }
select_code()
local rejected = assert(opencode.selection("plan"))
wait_for(function() return rejected.current_request == nil end)
assert(#prompts == 3, "A failed mode change must not send a prompt")
assert(vim.iter(notices):any(function(message) return message:find("could not confirm plan", 1, true) end))
processes[#processes].reject_mode = false
vim.api.nvim_buf_set_lines(rejected.bufnr, -1, -1, false, { "Include edge cases in the explanation." })
rejected:submit()
wait_for(function() return #prompts == 4 and rejected.current_request == nil end)
local retried = vim.json.encode(prompts[4].params.prompt)
assert(retried:find("local value = 4", 1, true) and retried:find("Include edge cases", 1, true))

behavior = { fail = true }
select_code()
local failed = assert(opencode.selection("plan"))
wait_for(function() return failed.current_request == nil end)
assert(#prompts == 4)
assert(vim.iter(notices):any(function(message) return message:find("Cannot start OpenCode in the container", 1, true) end))

behavior = {}
select_code("gg0" .. vim.keycode("<C-v>") .. "j4l")
local block = assert(opencode.selection("plan"))
wait_for(function() return #prompts == 5 and block.current_request == nil end)
assert(vim.json.encode(prompts[5].params.prompt):find("local\\nretur", 1, true))

local worktree = root .. " worktree"
vim.fn.mkdir(worktree .. "/nested", "p")
vim.fn.writefile({ "gitdir: unused-by-root-detection" }, worktree .. "/.git")
path = worktree .. "/nested/other.lua"
vim.fn.writefile({ "return 42" }, path)
vim.cmd.edit(vim.fn.fnameescape(path))
select_code("ggV")
local other = assert(opencode.selection("plan"))
wait_for(function() return #prompts == 6 and other.current_request == nil end)
assert(processes[#processes].cwd == worktree, "Each chat must use its own project, including worktree .git files")

local process = processes[3]
process.hold_mode = true
vim.api.nvim_set_current_buf(rejected.bufnr)
vim.api.nvim_buf_set_lines(rejected.bufnr, -1, -1, false, { "Interrupted request to retry." })
rejected:submit()
wait_for(function() return process.held and #process.held == 1 end)
rejected:stop()
wait_for(function() return vim.bo[rejected.bufnr].modifiable end)
rejected:submit()
wait_for(function() return #process.held == 2 end)
local pending_request = rejected.current_request
local notice_count = #notices
process.held[1](true)
wait_for(function() return #notices > notice_count and notices[#notices]:find("could not confirm", 1, true) end)
assert(rejected.current_request == pending_request, "An old mode failure must not cancel a new request")
process.held[2](false)
wait_for(function() return #prompts == 7 and rejected.current_request == nil end)
assert(vim.json.encode(prompts[7].params.prompt):find("Interrupted request to retry", 1, true))

local config = require("codecompanion.config")
assert(not pcall(config.interactions.inline.adapter))
assert(not pcall(config.interactions.background.adapter))
assert(config.interactions.background.chat.opts.enabled == false)
assert(vim.fn.getcwd() == root .. "/src", "The launcher must not change Neovim's cwd")
vim.system, vim.fn.executable = system, executable
vim.fn.delete(worktree, "rf")
vim.fn.delete(root, "rf")
print("PASS: selections, drafts, follow-ups, delayed/rejected modes, unsaved edits, cwd, host-access and startup errors")
vim.cmd("qa!")
