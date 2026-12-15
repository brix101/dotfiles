-- Maria's version: https://github.com/MariaSolOs/dotfiles/blob/4f21a12246c172f0ac462050c3257e33b43bbec3/.config/nvim/plugin/gitsigns.lua

local icons = require("icons")

require("vim-pack").add({
  {
    src = "lewis6991/gitsigns.nvim",
    opts = {
      signs = {
        add = { text = icons.git.changed_line },
        change = { text = icons.git.changed_line },
        delete = { text = icons.git.deleted_line },
        topdelete = { text = icons.git.deleted_line },
        changedelete = { text = icons.git.changed_line },
        untracked = { text = icons.git.changed_line },
      },
      signs_staged = {
        add = { text = icons.git.changed_line },
        change = { text = icons.git.changed_line },
        delete = { text = icons.git.deleted_line },
        topdelete = { text = icons.git.deleted_line },
        changedelete = { text = icons.git.changed_line },
      },
      preview_config = { border = "rounded" }, -- The blame and hunk windows
      on_attach = function(buffer)
        local gs = package.loaded.gitsigns

        local function map(mode, l, r, desc)
          vim.keymap.set(mode, l, r, { buffer = buffer, desc = desc, silent = true })
        end

        -- stylua: ignore start
        map("n", "]h", function()
          if vim.wo.diff then
            vim.cmd.normal({ "]c", bang = true })
          else
            gs.nav_hunk("next")
          end
        end, "Next Hunk")
        map("n", "[h", function()
          if vim.wo.diff then
            vim.cmd.normal({ "[c", bang = true })
          else
            gs.nav_hunk("prev")
          end
        end, "Prev Hunk")
        map("n", "]H", function() gs.nav_hunk("last") end, "Last Hunk")
        map("n", "[H", function() gs.nav_hunk("first") end, "First Hunk")
        map({ "n", "x" }, "<leader>ghs", ":Gitsigns stage_hunk<CR>", "Stage Hunk")
        map({ "n", "x" }, "<leader>ghr", ":Gitsigns reset_hunk<CR>", "Reset Hunk")
        map("n", "<leader>ghS", gs.stage_buffer, "Stage Buffer")
        map("n", "<leader>ghu", gs.undo_stage_hunk, "Undo Stage Hunk")
        map("n", "<leader>ghR", gs.reset_buffer, "Reset Buffer")
        map("n", "<leader>ghp", gs.preview_hunk_inline, "Preview Hunk Inline")
        map("n", "<leader>gb", function() gs.blame_line({ full = true }) end, "Git Blame Line")
        map("n", "<leader>ghb", function() gs.blame_line({ full = true }) end, "Blame Line")
        map("n", "<leader>ghB", function() gs.blame() end, "Blame Buffer")
        map("n", "<leader>ghd", gs.diffthis, "Diff This")
        map("n", "<leader>ghD", function() gs.diffthis("~") end, "Diff This ~")
        map({ "o", "x" }, "ih", ":<C-U>Gitsigns select_hunk<CR>", "GitSigns Select Hunk")
      end,
    },
    after = function()
      require("toggle")("<leader>uG", "git signs", function()
        return require("gitsigns.config").config.signcolumn
      end, function(enabled)
        require("gitsigns").toggle_signs(enabled)
      end)
    end,
  },
})
