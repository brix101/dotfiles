-- Maria's version: https://github.com/MariaSolOs/dotfiles/blob/4f21a12246c172f0ac462050c3257e33b43bbec3/.config/nvim/lua/lsp.lua
--
-- Which servers run is set in lua/languages.lua, and their settings in after/lsp/<server>.lua.
-- nvim-lspconfig only provides the defaults.
require("vim-pack").add({ { src = "neovim/nvim-lspconfig", module = false } })

local icons = require("icons")

--- "ERROR" -> "Error", as used in highlight group names
---@param severity string
local function capitalize(severity)
  return severity:sub(1, 1) .. severity:sub(2):lower()
end

-- Lines only show the severity, source and code. The message is in the float: `]d`, `[d`, <leader>d.
vim.diagnostic.config({
  underline = true,
  update_in_insert = false,
  severity_sort = true,
  signs = false,
  virtual_text = {
    prefix = "",
    spacing = 2,
    format = function(diagnostic)
      local short_sources = { ["Lua Diagnostics."] = "lua", ["Lua Syntax Check."] = "lua" }
      local text = icons.diagnostics[vim.diagnostic.severity[diagnostic.severity]]
      if diagnostic.source then
        text = ("%s %s"):format(text, short_sources[diagnostic.source] or diagnostic.source)
      end
      if diagnostic.code then
        text = ("%s[%s]"):format(text, diagnostic.code)
      end
      return text .. " "
    end,
  },
  float = {
    source = "if_many",
    prefix = function(diagnostic)
      local severity = vim.diagnostic.severity[diagnostic.severity]
      return (" %s "):format(icons.diagnostics[severity]), "Diagnostic" .. capitalize(severity)
    end,
  },
})

-- Inlay hints start off; <leader>uh turns them on everywhere
vim.g.inlay_hints = false
vim.keymap.set("n", "<leader>uh", "<cmd>ToggleInlayHints<cr>", { desc = "Toggle Inlay Hints" })

--- Size limits for the hover and signature windows.
local function float_opts()
  return {
    border = "rounded",
    max_height = math.floor(vim.o.lines * 0.5),
    max_width = math.floor(vim.o.columns * 0.4),
  }
end

--- Jumps between the references to the symbol under the cursor, within this file.
---@param count integer Negative to go backwards
---@param wrap? boolean Continue from the other end of the file
local function jump_reference(count, wrap)
  local buf, win = vim.api.nvim_get_current_buf(), vim.api.nvim_get_current_win()
  local cursor = vim.api.nvim_win_get_cursor(win)
  vim.lsp.buf_request_all(buf, "textDocument/documentHighlight", function(client)
    return vim.lsp.util.make_position_params(win, client.offset_encoding)
  end, function(responses)
    local moved = vim.api.nvim_get_current_win() ~= win or not vim.deep_equal(vim.api.nvim_win_get_cursor(win), cursor)
    if moved or vim.api.nvim_get_current_buf() ~= buf then
      return
    end
    local seen, starts, current = {}, {}, nil
    for client_id, response in pairs(responses) do
      local encoding = assert(vim.lsp.get_client_by_id(client_id)).offset_encoding
      for _, highlight in ipairs(response.result or {}) do
        local range = vim.range.lsp(buf, highlight.range, encoding)
        local key = range.start_row .. ":" .. range.start_col
        if not seen[key] then
          seen[key] = true
          table.insert(starts, { range.start_row + 1, range.start_col, range.end_row + 1, range.end_col })
        end
      end
    end
    table.sort(starts, function(a, b)
      return a[1] < b[1] or (a[1] == b[1] and a[2] < b[2])
    end)
    for index, position in ipairs(starts) do
      local after_start = cursor[1] > position[1] or (cursor[1] == position[1] and cursor[2] >= position[2])
      local before_end = cursor[1] < position[3] or (cursor[1] == position[3] and cursor[2] <= position[4])
      if after_start and before_end then
        current = index
      end
    end
    if not current then
      return
    end
    local target = current + count
    target = wrap and (target - 1) % #starts + 1 or math.min(math.max(target, 1), #starts)
    vim.cmd("normal! m'")
    vim.api.nvim_win_set_cursor(win, { starts[target][1], starts[target][2] })
  end)
end

vim.keymap.set("n", "<leader>cl", "<cmd>checkhealth vim.lsp<cr>", { desc = "Lsp Info" })

-- The leader keys on_attach sets only exist in files with a server. Elsewhere Neovim would read them as
-- normal commands (<leader>ca, then w, deletes a word), so they show a message instead.
for lhs, desc in pairs({
  ["<leader>ca"] = "Code Action",
  ["<leader>co"] = "Organize Imports",
  ["<leader>cc"] = "Run Codelens",
  ["<leader>cC"] = "Display Codelens",
  ["<leader>cx"] = "Fix All ESLint Errors",
  ["<leader>rn"] = "Rename",
}) do
  vim.keymap.set({ "n", "x" }, lhs, function()
    local has_server = #vim.lsp.get_clients({ bufnr = 0 }) > 0
    vim.notify(desc .. (has_server and ": not supported by this language server" or ": no language server here"))
  end, { desc = desc })
end

--- Sets up the keys and automatic features a server supports in a buffer. Can run again for the
--- same buffer, when a server adds a feature later.
---@param client vim.lsp.Client
---@param buf integer
local function on_attach(client, buf)
  ---@param lhs string
  ---@param rhs function|string
  ---@param desc string
  ---@param mode? string|string[]
  local function keymap(lhs, rhs, desc, mode)
    vim.keymap.set(mode or "n", lhs, rhs, { buf = buf, desc = desc })
  end

  if client:supports_method("textDocument/definition", buf) then
    keymap("gd", function()
      require("fzf-lua").lsp_definitions({ jump1 = true })
    end, "Goto Definition")
    keymap("gD", function()
      require("fzf-lua").lsp_definitions({ jump1 = false })
    end, "Peek Definition")
  end

  if client:supports_method("textDocument/declaration", buf) then
    keymap("grd", vim.lsp.buf.declaration, "Goto Declaration")
  end

  if client:supports_method("textDocument/references", buf) then
    keymap("grr", "<cmd>FzfLua lsp_references<cr>", "References")
  end

  if client:supports_method("textDocument/implementation", buf) then
    keymap("gi", vim.lsp.buf.implementation, "Goto Implementation")
    keymap("gI", "<cmd>FzfLua lsp_implementations<cr>", "Goto Implementation")
  end

  if client:supports_method("textDocument/typeDefinition", buf) then
    keymap("gy", "<cmd>FzfLua lsp_typedefs<cr>", "Goto Type Definition")
    keymap("gt", "<cmd>FzfLua lsp_typedefs<cr>", "Goto Type Definition")
  end

  if client:supports_method("textDocument/prepareCallHierarchy", buf) then
    keymap("gai", "<cmd>FzfLua lsp_incoming_calls<cr>", "C[a]lls Incoming")
    keymap("gao", "<cmd>FzfLua lsp_outgoing_calls<cr>", "C[a]lls Outgoing")
  end

  if client:supports_method("textDocument/documentSymbol", buf) then
    keymap("<leader>fs", "<cmd>FzfLua lsp_document_symbols<cr>", "Document Symbols")
    keymap("<leader>ss", "<cmd>FzfLua lsp_document_symbols<cr>", "LSP Symbols")
  end

  if client:supports_method("workspace/symbol", buf) then
    keymap("<leader>sS", "<cmd>FzfLua lsp_live_workspace_symbols<cr>", "LSP Workspace Symbols")
  end

  if client:supports_method("textDocument/hover", buf) then
    keymap("K", function()
      vim.lsp.buf.hover(float_opts())
    end, "Hover")
  end

  if client:supports_method("textDocument/signatureHelp", buf) then
    keymap("<C-k>", function()
      require("blink.cmp").hide() -- It would cover the signature
      vim.lsp.buf.signature_help(float_opts())
    end, "Signature Help", "i")
  end

  if client:supports_method("textDocument/rename", buf) then
    keymap("<leader>rn", vim.lsp.buf.rename, "Rename")
  end

  if client:supports_method("textDocument/documentColor", buf) then
    keymap("grc", function()
      vim.lsp.document_color.color_presentation()
    end, "Change Color Format", { "n", "x" })
  end

  if client:supports_method("textDocument/codeLens", buf) then
    keymap("<leader>cc", vim.lsp.codelens.run, "Run Codelens", { "n", "x" })
    keymap("<leader>cC", function()
      vim.lsp.codelens.enable(true, { bufnr = buf })
    end, "Display Codelens")
  end

  if client:supports_method("textDocument/codeAction", buf) then
    keymap("<leader>ca", vim.lsp.buf.code_action, "Code Action", { "n", "x" })
    keymap("<leader>co", function()
      vim.lsp.buf.code_action({ apply = true, context = { only = { "source.organizeImports" }, diagnostics = {} } })
    end, "Organize Imports")
    require("lightbulb").attach(buf)
  end

  -- Highlight the other uses of the symbol under the cursor, and jump between them
  if client:supports_method("textDocument/documentHighlight", buf) then
    keymap("]]", function()
      jump_reference(vim.v.count1)
    end, "Next Reference")
    keymap("[[", function()
      jump_reference(-vim.v.count1)
    end, "Prev Reference")
    keymap("<a-n>", function()
      jump_reference(vim.v.count1, true)
    end, "Next Reference")
    keymap("<a-p>", function()
      jump_reference(-vim.v.count1, true)
    end, "Prev Reference")

    local group = vim.api.nvim_create_augroup("lsp_references_" .. buf, { clear = true })
    vim.api.nvim_create_autocmd({ "CursorHold", "InsertLeave" }, {
      group = group,
      buf = buf,
      callback = function()
        -- The server may have stopped since
        if #vim.lsp.get_clients({ bufnr = buf, method = "textDocument/documentHighlight" }) > 0 then
          vim.lsp.buf.document_highlight()
        end
      end,
    })
    vim.api.nvim_create_autocmd({ "CursorMoved", "InsertEnter", "BufLeave" }, {
      group = group,
      buf = buf,
      callback = function()
        vim.lsp.buf.clear_references()
      end,
    })
  end

  -- Hide inlay hints while typing
  if client:supports_method("textDocument/inlayHint", buf) then
    vim.api.nvim_create_autocmd({ "InsertEnter", "InsertLeave" }, {
      group = vim.api.nvim_create_augroup("lsp_inlay_hints_" .. buf, { clear = true }),
      buf = buf,
      callback = function(event)
        if vim.g.inlay_hints then
          vim.lsp.inlay_hint.enable(event.event == "InsertLeave", { bufnr = buf })
        end
      end,
    })
  end

  if client.name == "eslint" then
    keymap("<leader>cx", function()
      client:request("workspace/executeCommand", {
        command = "eslint.applyAllFixes",
        arguments = { { uri = vim.uri_from_bufnr(buf), version = vim.lsp.util.buf_versions[buf] } },
      }, nil, buf)
    end, "Fix All ESLint Errors")
  end
end

vim.api.nvim_create_autocmd("LspAttach", {
  group = vim.api.nvim_create_augroup("lsp_attach", { clear = true }),
  callback = function(event)
    on_attach(assert(vim.lsp.get_client_by_id(event.data.client_id)), event.buf)
  end,
})

-- Some servers only announce a feature after attaching, so set up their buffers again
local register_capability = vim.lsp.handlers["client/registerCapability"]
vim.lsp.handlers["client/registerCapability"] = function(err, result, context)
  local response = register_capability(err, result, context)
  local client = vim.lsp.get_client_by_id(context.client_id)
  for buf in pairs(client and client.attached_buffers or {}) do
    on_attach(client, buf)
  end
  return response
end

-- Start the servers with the first file, once blink.cmp is loaded
vim.api.nvim_create_autocmd({ "BufReadPre", "BufNewFile" }, {
  group = vim.api.nvim_create_augroup("lsp_enable", { clear = true }),
  once = true,
  callback = function()
    vim.lsp.config("*", {
      capabilities = require("blink.cmp").get_lsp_capabilities({
        workspace = { fileOperations = { didRename = true, willRename = true } },
      }, true),
    })
    -- Not every `lsp/*.lua` file, as Maria does: nvim-lspconfig has hundreds
    vim.lsp.enable(require("languages").list("servers"))
  end,
})

-- Stay quiet when no server in the buffer supports a request
local buf_request = vim.lsp.buf_request
---@diagnostic disable-next-line: duplicate-set-field
vim.lsp.buf_request = function(buf, method, params, handler, on_unsupported)
  return buf_request(buf, method, params, handler, on_unsupported or function() end)
end
