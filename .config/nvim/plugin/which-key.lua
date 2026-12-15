-- Maria's version: https://github.com/MariaSolOs/dotfiles/blob/4f21a12246c172f0ac462050c3257e33b43bbec3/.config/nvim/plugin/miniclue.lua

local icons = require("icons")

require("vim-pack").add({
  {
    src = "folke/which-key.nvim",
    opts = {
      -- delay between pressing a key and opening which-key (milliseconds)
      -- delay = 400,
      preset = "helix",
      defaults = {},
      spec = {
        {
          -- the text objects themselves are labelled in plugin/mini.lua
          mode = { "o", "x" },
          { "a", group = "around" },
          { "i", group = "inside" },
          { "an", group = "next" },
          { "in", group = "next" },
          { "al", group = "last" },
          { "il", group = "last" },
        },
        { "<leader>c", group = "code" },
        { "<leader>f", group = "find" },
        { "<leader>g", group = "git" },
        { "<leader>gh", group = "hunks" },
        { "<leader>h", group = "harpoon", icon = { icon = icons.misc.harpoon .. " ", color = "green" } },
        { "<leader>o", group = "obsidian", icon = { icon = icons.misc.obsidian .. " ", color = "purple" } },
        { "<leader>n", group = "notification" },
        { "<leader>q", group = "quit/session" },
        { "<leader>r", group = "rename", icon = { icon = icons.misc.rename .. " ", color = "green" } },
        { "<leader>s", group = "search" },
        { "<leader>u", group = "ui" },
        { "<leader>x", group = "diagnostics/quickfix" },
        { "gr", group = "lsp actions", mode = { "n" } },
        { "[", group = "prev" },
        { "]", group = "next" },
        { "g", group = "goto" },
        { "gs", group = "surround" },
        { "z", group = "fold" },
        {
          "<leader>b",
          group = "buffer",
          expand = function()
            return require("which-key.extras").expand.buf()
          end,
        },
        {
          "<leader>w",
          group = "windows",
          proxy = "<c-w>",
          expand = function()
            return require("which-key.extras").expand.win()
          end,
        },
      },
    },
  },
})
