-- The window for notifications (ui2's "msg" window): top right, with a border.
-- Loaded from init.lua after ui2 is enabled.
--
-- ui2 has no option for the position and always uses the bottom right, so move the window after
-- each time ui2 places it. This is internal code: check it here first if messages break after an update.
local messages = require("vim._core.ui2.messages")
local ui = require("vim._core.ui2")
local set_pos = messages.set_pos

---@diagnostic disable-next-line: duplicate-set-field
messages.set_pos = function(target, ...)
  set_pos(target, ...) -- The other argument moves the cursor into the pager (g<)
  if (target == "msg" or target == nil) and vim.api.nvim_win_is_valid(ui.wins.msg) then
    pcall(vim.api.nvim_win_set_config, ui.wins.msg, {
      relative = "editor",
      anchor = "NE",
      row = 1, -- Below the tab bar
      col = vim.o.columns - 1,
      border = "rounded",
    })
  end
end
