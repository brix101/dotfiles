-- Maria's version: https://github.com/MariaSolOs/dotfiles/blob/4f21a12246c172f0ac462050c3257e33b43bbec3/.config/nvim/lsp/jsonls.lua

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
