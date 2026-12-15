-- Maria's versions:
-- https://github.com/MariaSolOs/dotfiles/blob/4f21a12246c172f0ac462050c3257e33b43bbec3/.config/nvim/plugin/flash.lua
-- https://github.com/MariaSolOs/dotfiles/blob/4f21a12246c172f0ac462050c3257e33b43bbec3/.config/nvim/plugin/grug-far.lua
--
-- Small plugins that need little or no configuration.
local map = vim.keymap.set

require("vim-pack").add({
  -- Better commentstrings for the built-in `gc`
  { src = "folke/ts-comments.nvim" },
  {
    src = "folke/flash.nvim",
    after = function()
      -- stylua: ignore start
      map({ "n", "x", "o" }, "s", function() require("flash").jump() end, { desc = "Flash" })
      map({ "n", "x", "o" }, "S", function() require("flash").treesitter() end, { desc = "Flash Treesitter" })
      map("o", "r", function() require("flash").remote() end, { desc = "Remote Flash" })
      map({ "o", "x" }, "R", function() require("flash").treesitter_search() end, { desc = "Treesitter Search" })
      map("c", "<c-s>", function() require("flash").toggle() end, { desc = "Toggle Flash Search" })
      -- stylua: ignore end
      map({ "n", "o", "x" }, "<c-space>", function()
        require("flash").treesitter({ actions = { ["<c-space>"] = "next", ["<BS>"] = "prev" } })
      end, { desc = "Treesitter Incremental Selection" })
    end,
  },
  {
    src = "folke/persistence.nvim",
    after = function()
      -- stylua: ignore start
      map("n", "<leader>qs", function() require("persistence").load() end, { desc = "Restore Session" })
      map("n", "<leader>qS", function() require("persistence").select() end, { desc = "Select Session" })
      map("n", "<leader>ql", function() require("persistence").load({ last = true }) end, { desc = "Restore Last Session" })
      map("n", "<leader>qd", function() require("persistence").stop() end, { desc = "Don't Save Current Session" })
      -- stylua: ignore end
    end,
  },
  {
    src = "MagicDuck/grug-far.nvim",
    opts = { headerMaxWidth = 80 },
    after = function()
      map({ "n", "x" }, "<leader>sr", function()
        local ext = vim.bo.buftype == "" and vim.fn.expand("%:e") or ""
        require("grug-far").open({
          transient = true,
          prefills = { filesFilter = ext ~= "" and "*." .. ext or nil },
        })
      end, { desc = "Search and Replace" })
    end,
  },
})
