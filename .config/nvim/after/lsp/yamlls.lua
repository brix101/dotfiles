-- Maria's version: https://github.com/MariaSolOs/dotfiles/blob/4f21a12246c172f0ac462050c3257e33b43bbec3/.config/nvim/lsp/yamlls.lua

---@type vim.lsp.Config
return {
  before_init = function(_, config)
    config.settings.yaml.schemas = require("schemastore").yaml.schemas()
  end,
  settings = {
    yaml = {
      -- SchemaStore.nvim supplies the schemas, so turn off the server's own list
      schemaStore = { enable = false, url = "" },
      customTags = { "!reference sequence" }, -- GitLab CI
    },
  },
}
