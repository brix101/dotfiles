local map = vim.keymap.set

--- Moves through Trouble's list when it is open, the quickfix list otherwise.
---@param trouble_move "next"|"prev"
---@param quickfix_move "cnext"|"cprev"
local function jump(trouble_move, quickfix_move)
  return function()
    local trouble = require("trouble")
    if trouble.is_open() then
      trouble[trouble_move]({ skip_groups = true, jump = true })
      return
    end
    local ok, err = pcall(vim.cmd[quickfix_move])
    if not ok then
      vim.notify(err, vim.log.levels.ERROR)
    end
  end
end

require("vim-pack").add({
  {
    src = "folke/trouble.nvim",
    opts = { modes = { lsp = { win = { position = "right" } } } },
    after = function()
      map("n", "<leader>xx", "<cmd>Trouble diagnostics toggle<cr>", { desc = "Diagnostics (Trouble)" })
      map(
        "n",
        "<leader>xX",
        "<cmd>Trouble diagnostics toggle filter.buf=0<cr>",
        { desc = "Buffer Diagnostics (Trouble)" }
      )
      map("n", "<leader>cs", "<cmd>Trouble symbols toggle<cr>", { desc = "Symbols (Trouble)" })
      map("n", "<leader>cS", "<cmd>Trouble lsp toggle<cr>", { desc = "LSP references/definitions/... (Trouble)" })
      map("n", "<leader>xl", "<cmd>Trouble loclist toggle<cr>", { desc = "Location List (Trouble)" })
      map("n", "<leader>xq", "<cmd>Trouble qflist toggle<cr>", { desc = "Quickfix List (Trouble)" })
      map("n", "[q", jump("prev", "cprev"), { desc = "Previous Trouble/Quickfix Item" })
      map("n", "]q", jump("next", "cnext"), { desc = "Next Trouble/Quickfix Item" })
    end,
  },
  { src = "nvim-lua/plenary.nvim", module = false },
  {
    src = "folke/todo-comments.nvim",
    after = function()
      -- stylua: ignore start
      map("n", "]t", function() require("todo-comments").jump_next() end, { desc = "Next Todo Comment" })
      map("n", "[t", function() require("todo-comments").jump_prev() end, { desc = "Previous Todo Comment" })
      map("n", "<leader>xt", "<cmd>Trouble todo toggle<cr>", { desc = "Todo (Trouble)" })
      map("n", "<leader>st", function() require("todo-comments.fzf").todo() end, { desc = "Todo" })
      map("n", "<leader>sT", function() require("todo-comments.fzf").todo({ keywords = { "TODO", "FIX", "FIXME" } }) end, { desc = "Todo/Fix/Fixme" })
      -- stylua: ignore end
    end,
  },
})
