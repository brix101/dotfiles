-- Every language in one place. plugin/treesitter.lua, plugin/mason.lua, lua/lsp.lua and
-- plugin/conform.lua read this file, so adding a language is one entry here.
--
-- nvim-lspconfig supplies each server's defaults; put your own settings for a server in
-- after/lsp/<server>.lua. Plugins for a single language are in plugin/languages.lua.

---@class Language
---@field parsers? string[] Treesitter parsers
---@field servers? string[] Language servers, by their nvim-lspconfig name
---@field tools? string[] Mason packages: servers, formatters, linters
---@field formatters? table<string, conform.FiletypeFormatter> conform.nvim formatters per filetype

-- Each runs only in projects that have its config file (plugin/conform.lua)
local web_format = { "oxfmt", "prettier", stop_after_first = true }
local component_format = { "oxfmt", "prettierd", stop_after_first = true }
local sql_format = { "sqlfluff" }

---@type table<string, Language>
local languages = {
  astro = {
    parsers = { "astro" },
    servers = { "astro" },
    tools = { "astro-language-server" },
    formatters = { astro = component_format },
  },
  c = {
    parsers = { "c", "cpp" },
    servers = { "clangd" },
    tools = { "clangd" },
  },
  docker = {
    parsers = { "dockerfile" },
    servers = { "dockerls", "docker_compose_language_service" },
    tools = { "dockerfile-language-server", "docker-compose-language-service" },
  },
  git = {
    parsers = { "diff", "git_config", "git_rebase", "gitattributes", "gitcommit", "gitignore" },
  },
  go = {
    parsers = { "go", "gomod", "gosum", "gowork" },
    servers = { "gopls" },
    tools = { "gopls", "goimports", "gofumpt" },
    formatters = { go = { "goimports", "gofumpt" } },
  },
  json = {
    parsers = { "json", "json5" },
    servers = { "jsonls" },
    tools = { "json-lsp" },
    formatters = { json = web_format, jsonc = web_format },
  },
  lua = {
    parsers = { "lua", "luadoc" },
    servers = { "lua_ls" },
    tools = { "lua-language-server", "stylua" },
    formatters = { lua = { "stylua" } },
  },
  markdown = {
    parsers = { "markdown", "markdown_inline" },
    servers = { "marksman" },
    tools = { "marksman" },
    formatters = { markdown = web_format, ["markdown.mdx"] = web_format },
  },
  python = {
    parsers = { "python", "ninja", "rst" },
    servers = { "pyright", "ruff" },
    tools = { "pyright", "ruff", "black" },
    formatters = { python = { "black" } },
  },
  rust = {
    -- rustaceanvim starts rust-analyzer, which comes from rustup (plugin/languages.lua)
    parsers = { "rust", "ron" },
  },
  shell = {
    parsers = { "bash" },
    servers = { "bashls" },
    tools = { "bash-language-server", "shellcheck", "shfmt" },
    formatters = { sh = { "shfmt" } },
  },
  sql = {
    parsers = { "sql" },
    tools = { "sqlfluff" },
    formatters = { sql = sql_format, mysql = sql_format, plsql = sql_format },
  },
  svelte = {
    parsers = { "svelte" },
    servers = { "svelte" },
    tools = { "svelte-language-server" },
    formatters = { svelte = component_format },
  },
  typescript = {
    parsers = { "javascript", "jsdoc", "tsx", "typescript" },
    servers = { "vtsls", "eslint", "oxlint" },
    tools = { "vtsls", "eslint-lsp", "oxlint", "oxfmt", "prettier", "prettierd", "js-debug-adapter" },
    formatters = {
      javascript = web_format,
      javascriptreact = web_format,
      typescript = web_format,
      typescriptreact = web_format,
    },
  },
  vue = {
    parsers = { "vue" },
    servers = { "vue_ls" },
    tools = { "vue-language-server" },
    formatters = { vue = component_format },
  },
  web = {
    parsers = { "css", "graphql", "html" },
    servers = { "cssls", "graphql", "html", "tailwindcss" },
    tools = { "css-lsp", "graphql-language-service-cli", "html-lsp", "tailwindcss-language-server" },
    formatters = { css = web_format, graphql = web_format, handlebars = web_format, html = web_format },
  },
  yaml = {
    parsers = { "yaml" },
    servers = { "yamlls" },
    tools = { "yaml-language-server" },
    formatters = { yaml = web_format },
  },
  zig = {
    parsers = { "zig" },
    servers = { "zls" },
    tools = { "zls" },
    formatters = { zig = { "zigfmt" } },
  },
  -- Highlighting only
  other = {
    parsers = { "proto", "query", "regex", "toml", "vim", "vimdoc", "xml" },
  },
}

local M = {}

--- Every language's entries for one field, sorted and without duplicates.
---@param field "parsers"|"servers"|"tools"
---@return string[]
function M.list(field)
  local found = {}
  for _, language in pairs(languages) do
    for _, item in ipairs(language[field] or {}) do
      found[item] = true
    end
  end
  local items = vim.tbl_keys(found)
  table.sort(items)
  return items
end

---@return table<string, conform.FiletypeFormatter>
function M.formatters_by_ft()
  local formatters = {}
  for _, language in pairs(languages) do
    formatters = vim.tbl_extend("error", formatters, language.formatters or {})
  end
  return formatters
end

return M
