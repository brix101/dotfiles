-- Maria's version: https://github.com/MariaSolOs/dotfiles/blob/4f21a12246c172f0ac462050c3257e33b43bbec3/.config/nvim/plugin/highlighturl.lua
--
-- Underlines links in every file. `gx` opens the one at the cursor (lua/actions.lua).
require("vim-pack").add({
  {
    src = "itchyny/vim-highlighturl",
    module = false,
    after = function()
      vim.api.nvim_create_autocmd("FileType", {
        group = vim.api.nvim_create_augroup("highlighturl_off", { clear = true }),
        desc = "Keep the pickers' own colors",
        pattern = "fzf",
        command = "call highlighturl#disable_local()",
      })
    end,
  },
})
