-- Maria's version: https://github.com/MariaSolOs/dotfiles/blob/4f21a12246c172f0ac462050c3257e33b43bbec3/.config/nvim/plugin/minifiles.lua

vim.api.nvim_create_autocmd("FileType", {
  pattern = "oil",
  callback = function()
    vim.opt_local.colorcolumn = ""
  end,
})

require("vim-pack").add({
  {
    src = "stevearc/oil.nvim",
    opts = {
      columns = { "icon" },
      confirmation = {
        border = "rounded",
      },
      float = {
        border = "rounded",
      },
      keymaps = {
        ["<C-h>"] = false,
        ["<M-h>"] = "actions.select_split",
      },
      view_options = {
        show_hidden = true,
      },
      win_options = {
        signcolumn = "yes:2",
      },
    },
    after = function()
      vim.keymap.set("n", "-", "<CMD>Oil<CR>", { desc = "Open parent directory" })
      vim.keymap.set("n", "<leader>e", function()
        require("oil").toggle_float()
      end, { desc = "Open Oil file explorer" })
    end,
  },
  {
    src = "malewicz1337/oil-git.nvim",
    opts = {
      show_file_highlights = true,
      show_directory_highlights = false,
      show_ignored_files = true,
    },
  },
})
