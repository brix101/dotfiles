-- LSP progress below the statusline, in the style of fidget.nvim but on one line:
-- the server's name, then each task with its percentage, or a check mark when it is done.
-- init.lua sends progress messages to the command line (ui2's "cmd" target).
local icons = require("icons")

local done_ttl = 3000 -- How long a finished task stays listed while others run, in ms
local busy_retry = 500 -- When to try again while a command is being typed, in ms

---@class LspProgressTask
---@field token string|integer
---@field title string
---@field percentage? integer
---@field done_at? integer

---@class LspProgressClient
---@field tasks LspProgressTask[] Oldest first
---@field shown? string The text last sent
---@field waiting? boolean

local clients = {} ---@type table<integer, LspProgressClient>

--- Merges tasks with the same title: lua_ls loads several workspaces at once.
---@param tasks LspProgressTask[]
---@return { title: string, progress: string, done: boolean }[]
local function summarize(tasks)
  local items, by_title = {}, {}
  for _, task in ipairs(tasks) do
    local item = by_title[task.title]
    if not item then
      item = { title = task.title, done = true }
      by_title[task.title] = item
      table.insert(items, item)
    end
    if not task.done_at then
      item.done = false
      -- The one that is furthest behind
      item.percentage = math.min(item.percentage or 100, task.percentage or 100)
      item.has_percentage = item.has_percentage or task.percentage ~= nil
    end
  end
  for _, item in ipairs(items) do
    item.progress = item.done and icons.misc.done or item.has_percentage and item.percentage .. "%" or "..."
  end
  return items
end

--- Shows the tasks of a client, when the text changed.
---@param client_id integer
local function render(client_id)
  local client, state = vim.lsp.get_client_by_id(client_id), clients[client_id]
  if not client or not state then
    clients[client_id] = nil
    return
  end

  -- Messages would pile up above a command or a prompt
  if vim.api.nvim_get_mode().mode:find("^[cr]") then
    if not state.waiting then
      state.waiting = true
      vim.defer_fn(function()
        state.waiting = false
        render(client_id)
      end, busy_retry)
    end
    return
  end

  local now = vim.uv.now()
  state.tasks = vim.tbl_filter(function(task)
    return not task.done_at or now - task.done_at < done_ttl
  end, state.tasks)
  local running = vim.iter(state.tasks):any(function(task)
    return not task.done_at
  end)

  local icon = running and icons.misc.progress or icons.misc.done
  local chunks = {
    { icon .. " ", running and "DiagnosticInfo" or "DiagnosticOk" },
    { client.name, "Title" },
  }
  local text = icon .. " " .. client.name
  local max_width = vim.o.columns - 15 -- A longer message would cover the statusline; leaves room for 'showcmd'
  for _, item in ipairs(summarize(state.tasks)) do
    local title = "  " .. item.title .. " "
    if vim.fn.strdisplaywidth(text .. title .. item.progress) > max_width then
      table.insert(chunks, { " " .. icons.misc.ellipsis, "Comment" })
      break
    end
    table.insert(chunks, { title })
    table.insert(chunks, { item.progress, item.done and "DiagnosticOk" or "Comment" })
    text = text .. title .. item.progress
  end

  if text ~= state.shown then
    state.shown = text
    -- One id for every server, so they share the line
    vim.api.nvim_echo(chunks, false, {
      id = "lsp-progress",
      kind = "progress",
      source = "vim.lsp",
      status = running and "running" or "success",
    })
  end
end

vim.api.nvim_create_autocmd("LspProgress", {
  group = vim.api.nvim_create_augroup("lsp_progress_message", { clear = true }),
  pattern = { "begin", "report", "end" },
  desc = "Show LSP progress as a message",
  callback = function(event)
    local client_id, params = event.data.client_id, event.data.params
    local value = params.value
    local state = clients[client_id] or { tasks = {} }
    clients[client_id] = state

    local task = vim.iter(state.tasks):find(function(item)
      return item.token == params.token
    end)
    if value.kind == "begin" then
      -- Avoid noisy messages while typing
      if vim.startswith(vim.api.nvim_get_mode().mode, "i") then
        return
      end
      if not task then
        task = { token = params.token }
        table.insert(state.tasks, task)
      end
      task.title, task.percentage, task.done_at = value.title, nil, nil
    end
    if not task then
      return
    end

    task.percentage = value.percentage or task.percentage
    if value.kind == "end" then
      task.done_at = vim.uv.now()
    end
    render(client_id)
  end,
})
