-- Maria's version: https://github.com/MariaSolOs/dotfiles/blob/main/.config/nvim/lsp/jsonls.lua

---@type vim.lsp.Config
return {
  before_init = function(_, config)
    config.settings.json.schemas = require("schemastore").json.schemas()
  end,
  settings = {
    json = {
      format = { enable = true },
      validate = { enable = true },
    },
  },
}
