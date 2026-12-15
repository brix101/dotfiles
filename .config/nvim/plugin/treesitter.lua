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
  end,
})
