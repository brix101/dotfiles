-- Maria's version: https://github.com/MariaSolOs/dotfiles/blob/4f21a12246c172f0ac462050c3257e33b43bbec3/.config/nvim/lua/lsp.lua
--
-- Which servers run is set in lua/languages.lua, and their settings in after/lsp/<server>.lua.
-- nvim-lspconfig only provides the defaults.
require("vim-pack").add({ { src = "neovim/nvim-lspconfig", module = false } })

local icons = require("icons")

vim.diagnostic.config({
  underline = true,
  update_in_insert = false,
  virtual_text = {
    spacing = 4,
    source = "if_many",
    prefix = icons.misc.dot,
  },
  severity_sort = true,
  signs = {
    text = {
      [vim.diagnostic.severity.ERROR] = icons.diagnostics.ERROR .. " ",
      [vim.diagnostic.severity.WARN] = icons.diagnostics.WARN .. " ",
      [vim.diagnostic.severity.HINT] = icons.diagnostics.HINT .. " ",
      [vim.diagnostic.severity.INFO] = icons.diagnostics.INFO .. " ",
    },
  },
})

vim.lsp.config("*", {
  capabilities = {
    workspace = {
      fileOperations = {
        didRename = true,
        willRename = true,
      },
    },
  },
})

vim.api.nvim_create_autocmd("LspAttach", {
  group = vim.api.nvim_create_augroup("lsp_keymaps", { clear = true }),
  callback = function(event)
    local client = assert(vim.lsp.get_client_by_id(event.data.client_id))

    --- Maps a key in this buffer, only if the server supports `method` (when given).
    ---@param mode string|string[]
    ---@param lhs string
    ---@param rhs function
    ---@param desc string
    ---@param method? string
    local function map(mode, lhs, rhs, desc, method)
      if not method or client:supports_method(method, event.buf) then
        vim.keymap.set(mode, lhs, rhs, { buf = event.buf, desc = desc, nowait = lhs == "gr" })
      end
    end

    -- stylua: ignore start
    map("n", "gd", function() Snacks.picker.lsp_definitions() end, "Goto Definition", "textDocument/definition")
    map("n", "gr", function() Snacks.picker.lsp_references() end, "References")
    map("n", "gi", vim.lsp.buf.implementation, "Goto Implementation")
    map("n", "gI", function() Snacks.picker.lsp_implementations() end, "Goto Implementation")
    map("n", "gt", function() Snacks.picker.lsp_type_definitions() end, "Goto Type Definition")
    map("n", "gD", vim.lsp.buf.declaration, "Goto Declaration")
    map("n", "gai", function() Snacks.picker.lsp_incoming_calls() end, "C[a]lls Incoming", "callHierarchy/incomingCalls")
    map("n", "gao", function() Snacks.picker.lsp_outgoing_calls() end, "C[a]lls Outgoing", "callHierarchy/outgoingCalls")
    map("n", "K", function() vim.lsp.buf.hover({ border = "rounded" }) end, "Hover")
    map("i", "<C-k>", function() vim.lsp.buf.signature_help({ border = "rounded" }) end, "Signature Help", "textDocument/signatureHelp")
    map({ "n", "x" }, "<leader>ca", vim.lsp.buf.code_action, "Code Action", "textDocument/codeAction")
    map({ "n", "x" }, "<leader>cc", vim.lsp.codelens.run, "Run Codelens", "textDocument/codeLens")
    map("n", "<leader>cC", function() vim.lsp.codelens.enable(true, { bufnr = event.buf }) end, "Display Codelens", "textDocument/codeLens")
    map("n", "<leader>cl", function() Snacks.picker.lsp_config() end, "Lsp Info")
    map("n", "<leader>co", function()
      vim.lsp.buf.code_action({ apply = true, context = { only = { "source.organizeImports" }, diagnostics = {} } })
    end, "Organize Imports", "textDocument/codeAction")
    map("n", "<leader>rn", vim.lsp.buf.rename, "Rename", "textDocument/rename")
    map("n", "<leader>rf", function() Snacks.rename.rename_file() end, "Rename File")
    map("n", "<leader>ss", function() Snacks.picker.lsp_symbols() end, "LSP Symbols", "textDocument/documentSymbol")
    map("n", "<leader>sS", function() Snacks.picker.lsp_workspace_symbols() end, "LSP Workspace Symbols", "workspace/symbol")
    map("n", "]]", function() Snacks.words.jump(vim.v.count1) end, "Next Reference", "textDocument/documentHighlight")
    map("n", "[[", function() Snacks.words.jump(-vim.v.count1) end, "Prev Reference", "textDocument/documentHighlight")
    map("n", "<a-n>", function() Snacks.words.jump(vim.v.count1, true) end, "Next Reference", "textDocument/documentHighlight")
    map("n", "<a-p>", function() Snacks.words.jump(-vim.v.count1, true) end, "Prev Reference", "textDocument/documentHighlight")
    -- stylua: ignore end

    if client:supports_method("textDocument/codeAction", event.buf) then
      require("lightbulb").attach(event.buf)
    end
  end,
})

vim.lsp.enable(require("languages").list("servers"))
