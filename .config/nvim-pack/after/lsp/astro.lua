---@type vim.lsp.Config
return {
  before_init = function(_, config)
    -- The server doesn't start without a TypeScript library: use the project's, or else
    -- the one Mason installs with it
    local project = vim.fs.joinpath(config.root_dir or vim.fn.getcwd(), "node_modules/typescript/lib")
    config.init_options.typescript.tsdk = vim.uv.fs_stat(project) and project
      or vim.fn.stdpath("data") .. "/mason/packages/astro-language-server/node_modules/typescript/lib"
  end,
}
