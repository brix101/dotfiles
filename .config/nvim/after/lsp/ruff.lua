---@type vim.lsp.Config
return {
  cmd_env = { RUFF_TRACE = "messages" },
  init_options = { settings = { logLevel = "error" } },
  on_attach = function(client)
    -- Pyright's hover is better
    client.server_capabilities.hoverProvider = false
  end,
}
