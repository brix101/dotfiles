-- Maria's version: https://github.com/MariaSolOs/dotfiles/blob/4f21a12246c172f0ac462050c3257e33b43bbec3/.config/nvim/plugin/treesitter.lua

local pack = require("vim-pack")

-- Parsers must match the plugin's queries, so update them together
pack.on_change("nvim-treesitter", function()
  vim.schedule(function()
    require("nvim-treesitter").update()
  end)
end)

pack.add({
  {
    src = "nvim-treesitter/nvim-treesitter",
    version = "main",
    after = function()
      require("nvim-treesitter").install(require("languages").list("parsers"))
    end,
  },
  -- Only for its queries: the function and class text objects in plugin/mini.lua
  { src = "nvim-treesitter/nvim-treesitter-textobjects", version = "main", module = false },
  -- Pins the start of the current function or block to the top of the window
  {
    src = "nvim-treesitter/nvim-treesitter-context",
    module = "treesitter-context",
    opts = {
      max_lines = 3,
      multiline_threshold = 1, -- Show only the first line of a long function signature
      min_window_height = 20,
    },
    after = function()
      local context = require("treesitter-context")
      vim.keymap.set("n", "[c", function()
        if vim.wo.diff then
          return "[c" -- Previous change
        end
        vim.schedule(function()
          context.go_to_context(vim.v.count1)
        end)
        return "<Ignore>"
      end, { desc = "Jump to Context", expr = true })

      vim.keymap.set("n", "<leader>uT", context.toggle, { desc = "Toggle Sticky Context" })
    end,
  },
})

vim.api.nvim_create_autocmd("FileType", {
  group = vim.api.nvim_create_augroup("treesitter_start", { clear = true }),
  callback = function(event)
    local language = vim.treesitter.language.get_lang(event.match)
    if not language or not vim.treesitter.language.add(language) then
      return
    end
    vim.treesitter.start(event.buf, language)
    vim.bo[event.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"

    -- Files open unfolded ('foldlevel' in lua/options.lua); `za` folds the block at the cursor
    for _, win in ipairs(vim.fn.win_findbuf(event.buf)) do
      if not vim.wo[win].diff then
        vim.wo[win][0].foldmethod = "expr"
        vim.wo[win][0].foldexpr = "v:lua.vim.treesitter.foldexpr()"
      end
    end
  end,
})
