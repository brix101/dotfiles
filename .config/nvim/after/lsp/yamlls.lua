-- Maria's version: https://github.com/MariaSolOs/dotfiles/blob/main/.config/nvim/lsp/yamlls.lua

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
