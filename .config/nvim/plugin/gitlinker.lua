-- Maria's version: https://github.com/MariaSolOs/dotfiles/blob/4f21a12246c172f0ac462050c3257e33b43bbec3/.config/nvim/plugin/gitlinker.lua
--
-- Links to the current line or selection on GitHub and GitLab, fixed to the current commit.
require("vim-pack").add({
  {
    src = "linrongbin16/gitlinker.nvim",
    module = "gitlinker",
    after = function()
      vim.keymap.set({ "n", "x" }, "<leader>gB", "<cmd>GitLink!<cr>", { desc = "Open in Browser" })
      vim.keymap.set({ "n", "x" }, "<leader>gy", "<cmd>GitLink<cr>", { desc = "Copy Link" })
    end,
  },
})
