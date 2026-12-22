local M = {}

function M.setup()
  local acp = require("codecompanion.acp")
  local new = acp.new

  -- v19 has no process/session cwd option and does not enforce client capabilities.
  acp.new = function(args)
    if args.adapter.name ~= "opencode_container" then
      return new(args)
    end
    local path = args.chat and args.chat.buffer_context.path or vim.fn.getcwd()
    local root = vim.fs.root(path, ".git") or vim.fn.getcwd()
    root = assert(vim.uv.fs_realpath(root), "OpenCode project directory is unavailable")
    args.opts = vim.tbl_extend("force", args.opts or {}, {
      job = function(command, opts, on_exit)
        opts.cwd = root
        local stderr, receive = "", opts.stderr
        opts.stderr = function(err, data)
          stderr = (stderr .. (data or "")):sub(-4096)
          if receive then receive(err, data) end
        end
        return vim.system(command, opts, function(result)
          if result.code ~= 0 and result.signal == 0 then
            vim.schedule(function()
              vim.notify("OpenCode launcher exited with code " .. result.code .. ":\n" .. stderr, vim.log.levels.ERROR)
            end)
          end
          on_exit(result)
        end)
      end,
    })
    local connection = new(args)
    local request = connection.send_rpc_request
    connection.send_rpc_request = function(self, method, params)
      if method == "session/new" or method == "session/load" or method == "session/list" then
        params = vim.tbl_extend("force", params, { cwd = root })
      end
      return request(self, method, params)
    end
    local dispatch = connection.handle_incoming_request_or_notification
    connection.handle_incoming_request_or_notification = function(self, message)
      local namespace = type(message.method) == "string" and message.method:match("^([^/]+)/")
      if namespace == "fs" or namespace == "terminal" then
        if message.id ~= nil then
          self:send_error(message.id, "Host access is disabled; use tools inside the container", -32601)
        end
        return
      end
      return dispatch(self, message)
    end
    return connection
  end

  -- Upstream starts sessions asynchronously and treats failed mode changes as optional.
  local handler = require("codecompanion.interactions.chat.acp.handler")
  local ensure_session = handler.ensure_session
  handler.ensure_session = function(self)
    local pending_request = self.chat.current_request
    if not ensure_session(self) then return false end
    if self.chat.adapter.name ~= "opencode_container" then return true end
    local connection = self.chat.acp_connection
    local mode = self.chat.adapter.defaults.session_config_options.mode
    if connection:set_config_option("mode", mode) then
      for _, option in ipairs(connection:get_config_options()) do
        if option.category == "mode" and option.currentValue == mode then return true end
      end
    end
    vim.notify("OpenCode could not confirm " .. mode .. " mode; request not sent.", vim.log.levels.ERROR)
    local chat = self.chat
    if pending_request and chat.current_request == pending_request and not pending_request.prompt then
      chat.current_request.cancel()
      chat.current_request = nil
      local last = chat.messages[#chat.messages]
      if last and last.role == "user" and not (last._meta or {}).sent then
        table.remove(chat.messages)
      end
      chat.header_line = (require("codecompanion.interactions.chat.parser").headers(chat) or 0) + 1
      chat:restore()
    end
    return false
  end

  local function disabled()
    error("Only OpenCode ACP chat is configured; use the selection shortcuts or CodeCompanionChat")
  end

  require("codecompanion").setup({
    display = { chat = { window = { position = "right" } } },
    adapters = {
      http = { opts = { show_presets = false } },
      acp = {
        opts = { show_presets = false },
        opencode_container = function()
          return require("codecompanion.adapters.acp").extend("opencode", {
            name = "opencode_container",
            formatted_name = "OpenCode (container)",
            commands = { default = { "opencode-acp" } },
            defaults = { session_config_options = { mode = "plan" } },
            parameters = {
              clientCapabilities = {
                fs = { readTextFile = false, writeTextFile = false },
                terminal = false,
              },
            },
          })
        end,
      },
    },
    interactions = {
      chat = { adapter = "opencode_container" },
      inline = { adapter = disabled },
      cmd = { adapter = disabled },
      background = {
        adapter = disabled,
        chat = { opts = { enabled = false } },
        gates = { judge = { enabled = false } },
      },
    },
  })
end

function M.selection(mode)
  if vim.fn.executable("opencode-acp") ~= 1 then
    return vim.notify("opencode-acp is not on Neovim's PATH. Install your local OpenCode ACP launcher.", vim.log.levels.ERROR)
  end
  local visual = vim.fn.mode()
  if visual ~= "v" and visual ~= "V" and visual ~= "\22" then
    return vim.notify("Select code with v, V or Ctrl-V first.", vim.log.levels.WARN)
  end
  local context = require("codecompanion.utils.context").get()
  if context.path == "" or context.buftype ~= "" then
    return vim.notify("Select code in a named file buffer.", vim.log.levels.WARN)
  end
  local root = vim.fs.root(context.path, ".git") or vim.fn.getcwd()
  root = assert(vim.uv.fs_realpath(root), "OpenCode project directory is unavailable")
  local function saved()
    for _, buffer in ipairs(vim.api.nvim_list_bufs()) do
      local name = vim.api.nvim_buf_get_name(buffer)
      name = vim.uv.fs_realpath(name) or name
      if vim.bo[buffer].modified and vim.bo[buffer].buftype == ""
        and name:sub(1, #root + 1) == root .. "/" then
        vim.notify("Save modified project buffers before asking OpenCode to edit files.", vim.log.levels.WARN)
        return false
      end
    end
    return true
  end
  if mode == "build" and not saved() then return end

  local first, last = vim.fn.getpos("v"), vim.fn.getpos(".")
  local lines = vim.fn.getregion(first, last, { type = visual, exclusive = vim.o.selection == "exclusive" })
  local block = require("codecompanion.utils.markdown").form_codeblock(table.concat(lines, "\n"), { ft = context.filetype })
  local location = string.format("Project: %s\nFile: %s, lines %d-%d\n\n%s", root, context.path,
    math.min(first[2], last[2]), math.max(first[2], last[2]), block)
  local prompt
  if mode == "plan" then
    prompt = "Explain the selected code in the context of this project. Inspect relevant callers, dependencies "
      .. "and tests; cite the files that explain its role. Do not modify any files. "
      .. "The selection is an editor snapshot and may contain unsaved changes.\n\n" .. location
  else
    prompt = "Implement the requested change to the selected code in the context of this project. "
      .. "Inspect relevant callers and dependencies, make the smallest complete change, update affected tests, "
      .. "and report what you verified. Preserve unrelated work. Do not commit or push.\n\n"
      .. location .. "\n\nRequested change:\n"
  end
  local adapter = require("codecompanion.adapters").resolve("opencode_container", { mode = mode })
  vim.api.nvim_feedkeys(vim.keycode("<Esc>"), "nx", false)
  return require("codecompanion").chat({
    context = context,
    params = { adapter = adapter },
    user_prompt = prompt,
    stop_context_insertion = true,
    auto_submit = mode == "plan",
    approval_mode = "ask",
    callbacks = { on_before_submit = mode == "build" and saved or nil },
  })
end

return M
