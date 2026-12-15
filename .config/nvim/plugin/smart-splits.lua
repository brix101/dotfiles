-- Seamless <C-h/j/k/l> navigation between Neovim splits and Rex panes.
-- Rex's side is .config/rex/brix/smart_splits.lua.
require("vim-pack").add({
  { src = "rawnly/smart-splits-backend-rex" },
  {
    src = "smart-splits-nvim/smart-splits.nvim",
    version = vim.version.range("^3.0.0"),
    opts = {
      -- Do nothing at the outer edge.
      move = { at_edge = "stop" },
      mux = { backend = { "smart-splits-backend-rex" } },
    },
    after = function()
      for key, direction in pairs({ h = "left", j = "down", k = "up", l = "right" }) do
        vim.keymap.set("n", "<C-" .. key .. ">", function()
          require("smart-splits")["move_cursor_" .. direction]()
        end, { desc = "Navigate " .. direction .. " (Vim/Rex)" })
      end
    end,
  },
})
