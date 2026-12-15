-- Maria's version: https://github.com/MariaSolOs/dotfiles/blob/main/.config/nvim/lsp/lua_ls.lua

---@type vim.lsp.Config
return {
  settings = {
    Lua = {
      runtime = { version = "LuaJIT" },
      diagnostics = { globals = { "vim", "Snacks" } },
      workspace = {
        checkThirdParty = false,
        library = vim.api.nvim_get_runtime_file("", true),
      },
      hint = { enable = false },
      format = { enable = false }, -- stylua formats
      telemetry = { enable = false },
    },
  },
}
