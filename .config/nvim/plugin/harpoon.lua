require("vim-pack").add({
  { src = "nvim-lua/plenary.nvim", module = false },
  {
    src = "ThePrimeagen/harpoon",
    version = "harpoon2",
    module = false, -- setup() is a method here, called below
    after = function()
      local harpoon = require("harpoon")
      harpoon:setup({
        menu = { width = vim.api.nvim_win_get_width(0) - 4 },
        settings = { save_on_toggle = true },
      })

      local map = vim.keymap.set
      -- stylua: ignore start
      map("n", "<leader>ha", function() harpoon:list():add() end, { desc = "add file" })
      map("n", "<leader>hl", function() harpoon.ui:toggle_quick_menu(harpoon:list()) end, { desc = "quick menu" })
      map("n", "<leader>hr", function() harpoon:list():remove() end, { desc = "remove file" })
      map("n", "<leader>hc", function() harpoon:list():clear() end, { desc = "clear files" })
      for i = 1, 4 do
        map("n", "<leader>" .. i, function() harpoon:list():select(i) end, { desc = "harpoon " .. i })
      end
      -- stylua: ignore end
    end,
  },
})
