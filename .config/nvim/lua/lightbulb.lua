-- Maria's version: https://github.com/MariaSolOs/dotfiles/blob/4f21a12246c172f0ac462050c3257e33b43bbec3/.config/nvim/lua/lightbulb.lua
--
-- Shows a lightbulb at the end of the cursor's line when a code action (<leader>ca) is
-- available there. Asks every server at once, so one with no actions can't hide another's.
local M = {}

local icon = require("icons").diagnostics.HINT
local namespace = vim.api.nvim_create_namespace("lightbulb")
local method = "textDocument/codeAction"
local timer = assert(vim.uv.new_timer())

---@param buf integer
local function hide(buf)
  timer:stop()
  if vim.api.nvim_buf_is_valid(buf) then
    vim.api.nvim_buf_clear_namespace(buf, namespace, 0, -1)
  end
end

--- Asks the servers for code actions on the cursor's line, then shows the lightbulb.
---@param buf integer
local function request(buf)
  if vim.api.nvim_get_current_buf() ~= buf or #vim.lsp.get_clients({ bufnr = buf, method = method }) == 0 then
    return
  end
  local line = vim.api.nvim_win_get_cursor(0)[1] - 1

  vim.lsp.buf_request_all(buf, method, function(client)
    local params = vim.lsp.util.make_range_params(0, client.offset_encoding)
    ---@cast params lsp.CodeActionParams
    params.context = {
      diagnostics = vim.lsp.diagnostic.from(vim.diagnostic.get(buf, { lnum = line })),
      triggerKind = vim.lsp.protocol.CodeActionTriggerKind.Automatic,
    }
    return params
  end, function(responses)
    local available = false
    for _, response in pairs(responses) do
      available = available or (response.result ~= nil and #response.result > 0)
    end
    -- The cursor may have moved on while the servers were answering
    local here = vim.api.nvim_get_current_buf() == buf and vim.api.nvim_win_get_cursor(0)[1] - 1 == line
    if not available or not here or vim.startswith(vim.api.nvim_get_mode().mode, "i") then
      return
    end
    vim.api.nvim_buf_clear_namespace(buf, namespace, 0, -1)
    vim.api.nvim_buf_set_extmark(buf, namespace, line, 0, {
      virt_text = { { " " .. icon, "DiagnosticSignHint" } },
      virt_text_pos = "eol",
      hl_mode = "combine",
    })
  end)
end

--- Keeps the lightbulb up to date in a buffer. Safe to call once per attached server.
---@param buf integer
function M.attach(buf)
  local group = vim.api.nvim_create_augroup("lightbulb_" .. buf, { clear = true })
  vim.api.nvim_create_autocmd({ "CursorMoved", "InsertLeave" }, {
    group = group,
    buf = buf,
    desc = "Update the code action lightbulb",
    callback = function()
      hide(buf)
      timer:start(
        100,
        0,
        vim.schedule_wrap(function()
          request(buf)
        end)
      )
    end,
  })
  vim.api.nvim_create_autocmd({ "InsertEnter", "BufLeave" }, {
    group = group,
    buf = buf,
    desc = "Hide the code action lightbulb",
    callback = function()
      hide(buf)
    end,
  })
end

return M
