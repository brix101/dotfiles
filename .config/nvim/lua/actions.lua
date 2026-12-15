-- Functions run by the keys in lua/keymaps.lua
local M = {}

--- Copies the messages of the diagnostics on the current line.
function M.copy_line_diagnostics_to_clipboard()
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

--- Opens the link at the cursor in the browser: a Markdown link, a plain one, or the word itself.
function M.open_link()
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

return M
