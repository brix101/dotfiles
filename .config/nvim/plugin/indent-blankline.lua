-- Maria's version: https://github.com/MariaSolOs/dotfiles/blob/4f21a12246c172f0ac462050c3257e33b43bbec3/.config/nvim/plugin/ibl.lua

require("vim-pack").add({
  {
    src = "lukas-reineke/indent-blankline.nvim",
    module = "ibl",
    opts = {
      indent = { char = require("icons").misc.vertical_bar },
      scope = { show_start = false, show_end = false },
    },
  },
})
