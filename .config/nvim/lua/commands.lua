-- Maria's version: https://github.com/MariaSolOs/dotfiles/blob/4f21a12246c172f0ac462050c3257e33b43bbec3/.config/nvim/lua/commands.lua

vim.api.nvim_create_user_command("ToggleFormat", function()
  -- The same switch as :ConformDisable and :ConformEnable (plugin/conform.lua)
  vim.g.disable_autoformat = not vim.g.disable_autoformat
  vim.notify(("%s format on save"):format(vim.g.disable_autoformat and "Disabled" or "Enabled"))
end, { desc = "Toggle format on save" })

vim.api.nvim_create_user_command("ToggleInlayHints", function()
  vim.g.inlay_hints = not vim.g.inlay_hints
  vim.notify(("%s inlay hints"):format(vim.g.inlay_hints and "Enabled" or "Disabled"))

  -- While typing they stay hidden, until you leave insert mode (lua/lsp.lua)
  local mode = vim.api.nvim_get_mode().mode
  vim.lsp.inlay_hint.enable(vim.g.inlay_hints and not vim.startswith(mode, "i"))
end, { desc = "Toggle inlay hints" })

vim.api.nvim_create_user_command("Scratch", function()
  vim.cmd("botright 10new")
  local buf = vim.api.nvim_get_current_buf()
  vim.bo[buf].buftype = "nofile"
  vim.bo[buf].bufhidden = "wipe"
  vim.bo[buf].swapfile = false
  vim.bo[buf].filetype = "scratch"
end, { desc = "Open a scratch buffer, gone once closed" })
