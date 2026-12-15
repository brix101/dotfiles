-- Maria's version: https://github.com/MariaSolOs/dotfiles/blob/4f21a12246c172f0ac462050c3257e33b43bbec3/.config/nvim/lua/marks.lua
--
-- Shows the letter of each mark (`ma`, `mB`) next to its line.
local namespace = vim.api.nvim_create_namespace("mark_signs")

---@param buf integer
---@param mark vim.fn.getmarklist.ret.item
local function show(buf, mark)
  -- Fails harmlessly for a mark past the end of the file
  pcall(vim.api.nvim_buf_set_extmark, buf, namespace, mark.pos[2] - 1, 0, {
    sign_text = mark.mark:sub(2),
    sign_hl_group = "DiagnosticSignOk",
  })
end

vim.api.nvim_set_decoration_provider(namespace, {
  on_win = function(_, _, buf, top, bottom)
    local file = vim.api.nvim_buf_get_name(buf)
    if file == "" then
      return
    end
    vim.api.nvim_buf_clear_namespace(buf, namespace, top, bottom)

    -- Capital letters work across files
    for _, mark in ipairs(vim.fn.getmarklist()) do
      if mark.mark:match("^.[A-Z]$") and vim.fn.fnamemodify(mark.file, ":p") == file then
        show(buf, mark)
      end
    end
    for _, mark in ipairs(vim.fn.getmarklist(buf)) do
      if mark.mark:match("^.[a-z]$") then
        show(buf, mark)
      end
    end
  end,
})

-- Update the signs right after setting a mark
vim.on_key(function(_, typed)
  if typed:sub(1, 1) == "m" then
    vim.schedule(function()
      for _, win in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
        vim.api.nvim__redraw({ win = win, range = { 0, -1 } })
      end
    end)
  end
end, namespace)
