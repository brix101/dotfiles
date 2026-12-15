local M = {}

--- Returns the current cursor position.
--- @param opts? { zero_indexed?: boolean } Optional. A table of options with the following field:
---        zero_indexed (boolean): if true, the returned row will be 0-indexed.
--- @return { row: integer, col: integer } A table with keys `row` and `col`.
local function get_cursor_position(opts)
  opts = opts or {}
  local zero_indexed = opts.zero_indexed or false

  -- Get the current window's cursor position.
  -- vim.api.nvim_win_get_cursor returns a table with { row, col }
  local pos = vim.api.nvim_win_get_cursor(0)

  if zero_indexed then
    -- Adjust the row to be 0-indexed.
    return { row = pos[1] - 1, col = pos[2] }
  else
    return { row = pos[1], col = pos[2] }
  end
end

M.get_cursor_position = get_cursor_position

local function copy_line_diagnostics_to_clipboard()
  local bufnr = vim.api.nvim_get_current_buf()
  local line = vim.api.nvim_win_get_cursor(0)[1] - 1

  local diagnostics = vim.diagnostic.get(bufnr, { lnum = line })

  if #diagnostics == 0 then
    vim.notify("No diagnostics on the current line.")
    return
  end

  local messages = vim.tbl_map(function(d)
    return d.message
  end, diagnostics)

  vim.fn.setreg("+", table.concat(messages, "\n"))
  vim.notify("Diagnostics copied to clipboard.")
end

M.copy_line_diagnostics_to_clipboard = copy_line_diagnostics_to_clipboard

--- Opens the link at the cursor in the browser: a Markdown link, a plain one, or the word itself.
local function open_link()
  local line = vim.api.nvim_get_current_line()
  local col = vim.fn.col(".")

  -- [text](url)
  for first, url, last in line:gmatch("()%[[^%]]*%]%((%S-)%)()") do
    if col >= first and col < last then
      vim.ui.open(url)
      return
    end
  end

  for first, url in line:gmatch("()(https?://[%w%-_.~:/?#@!$&'*+,;=%%()]+)") do
    -- Leave out punctuation that belongs to the sentence, and a closing bracket around the link
    url = url:gsub("[.,;:!?']+$", "")
    while url:sub(-1) == ")" and select(2, url:gsub("%)", "")) > select(2, url:gsub("%(", "")) do
      url = url:sub(1, -2):gsub("[.,;:!?']+$", "")
    end
    if col >= first and col < first + #url then
      vim.ui.open(url)
      return
    end
  end

  vim.ui.open(vim.fn.expand("<cWORD>"))
end

M.open_link = open_link

return M
