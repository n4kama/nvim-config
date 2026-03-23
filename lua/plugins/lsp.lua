-- LSP (Language intelligence)
return {
  "neovim/nvim-lspconfig",
  event = { "BufReadPre", "BufNewFile" },
  dependencies = {
    -- Package manager for language servers
    "mason-org/mason.nvim",
    "mason-org/mason-lspconfig.nvim",
    -- LSP completion
    "hrsh7th/nvim-cmp",
    "hrsh7th/cmp-nvim-lsp",
    "hrsh7th/cmp-buffer",
    "hrsh7th/cmp-path",
  },
  config = function()
    local cmp = require("cmp")

    -- Installed servers
    -- Only Mason-compatible servers should be added here.
    -- For servers absent from Mason but compatible with nvim-lspconfig,
    -- add the after Mason's setup.
    local mason_servers = { "lua_ls", "marksman" }

    -- Ensure Mason installs the servers above
    require("mason").setup()
    require("mason-lspconfig").setup({
      ensure_installed = mason_servers,
    })

    -- Adding additional servers that aren't in Mason.
    -- Make sure to install them manually,
    -- and that they're compatible with nvim-lspconfig.
    local servers = vim.list_extend({}, mason_servers)
    table.insert(servers, "nixd")

    -- Configure keymaps
    local on_attach = function(_, bufnr)
      local map = function(mode, lhs, rhs, desc)
        vim.keymap.set(mode, lhs, rhs, { buffer = bufnr, desc = desc })
      end

      -- Core LSP actions
      map("n", "gd", vim.lsp.buf.definition, "LSP: Go to definition")
      map("n", "K", vim.lsp.buf.hover, "LSP: Hover")
      map("n", "<leader>rn", vim.lsp.buf.rename, "LSP: Rename")
      map({ "n", "v" }, "<leader>ca", vim.lsp.buf.code_action, "LSP: Code action")

      -- Diagnostic navigation
      map("n", "<leader>do", vim.diagnostic.open_float, "Diagnostics: Open float")
    end

    -- Capabilities are how LSP servers and clients communicate features.
    -- For now, we just want default capabilities from nvim-cmp to enable completion.
    local capabilities = require("cmp_nvim_lsp").default_capabilities()

    for _, server in ipairs(servers) do
      -- Modify the code below to add any server-specific configuration.
      vim.lsp.config(server, {
        on_attach = on_attach,
        capabilities = capabilities,
      })
      vim.lsp.enable(server)
    end

    -- Configure auto-completion settings
    cmp.setup({
      sources = {
        { name = "nvim_lsp" },
        { name = "buffer" },
        { name = "path" },
      },
      mapping = cmp.mapping.preset.insert({
				['<C-p>'] = cmp.mapping.select_prev_item(),
				['<C-n>'] = cmp.mapping.select_next_item(), -- Changed <C-m> to <C-n> (Standard), but feel free to revert
				["<CR>"] = cmp.mapping.confirm({ select = false }),

				-- Add the Supertab mappings
				["<Tab>"] = cmp.mapping(function(fallback)
					if cmp.visible() then
						cmp.select_next_item()
					else
						fallback() -- Inserts a real tab if no menu is open and no word is typed
					end
				end, { "i", "s" }),

				["<S-Tab>"] = cmp.mapping(function(fallback)
					if cmp.visible() then
						cmp.select_prev_item()
					else
						fallback()
					end
				end, { "i", "s" }),
      }),
    })
  end,
}
