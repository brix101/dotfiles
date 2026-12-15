--- Maps a key that switches something on or off, and says which.
---@param lhs string
---@param name string
---@param get fun(): boolean
---@param set fun(enabled: boolean)
return function(lhs, name, get, set)
  vim.keymap.set("n", lhs, function()
    local enabled = not get()
    set(enabled)
    vim.notify(("%s %s"):format(enabled and "Enabled" or "Disabled", name))
  end, { desc = "Toggle " .. name })
end
