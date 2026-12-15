local packages = vim.fn.stdpath("data") .. "/mason/packages/"

-- TypeScript support inside Vue files, and for importing Svelte and Astro components
local global_plugins = {
  {
    name = "@vue/typescript-plugin",
    location = packages .. "vue-language-server/node_modules/@vue/language-server",
    languages = { "vue" },
    configNamespace = "typescript",
    enableForWorkspaceTypeScriptVersions = true,
  },
  {
    name = "typescript-svelte-plugin",
    location = packages .. "svelte-language-server/node_modules/typescript-svelte-plugin",
    enableForWorkspaceTypeScriptVersions = true,
  },
  {
    name = "@astrojs/ts-plugin",
    location = packages .. "astro-language-server/node_modules/@astrojs/ts-plugin",
    enableForWorkspaceTypeScriptVersions = true,
  },
}

local language_settings = {
  updateImportsOnFileMove = { enabled = "always" },
  suggest = {
    completeFunctionCalls = true,
    -- Enable auto imports
    includeCompletionsForModuleExports = true,
    includeCompletionsForImportStatements = true,
    autoImports = true, -- Adding this as it is the standard VS Code/vtsls equivalent
  },
  inlayHints = {
    enumMemberValues = { enabled = true },
    functionLikeReturnTypes = { enabled = true },
    parameterNames = { enabled = "literals" },
    parameterTypes = { enabled = true },
    propertyDeclarationTypes = { enabled = true },
    variableTypes = { enabled = false },
  },
}

--- Asks for a destination, then moves the selected code there ("Move to file" code action).
---@param client vim.lsp.Client
local function add_move_to_file(client)
  client.commands["_typescript.moveToFileRefactoring"] = function(command, ctx)
    ---@type string, string, lsp.Range
    local action, uri, range = unpack(command.arguments)

    local function move(newf)
      client:request("workspace/executeCommand", {
        command = command.command,
        arguments = { action, uri, range, newf },
      })
    end

    local fname = vim.uri.to_fname(uri)
    client:request("workspace/executeCommand", {
      command = "typescript.tsserverRequest",
      arguments = {
        "getMoveToRefactoringFileSuggestions",
        {
          file = fname,
          startLine = range.start.line + 1,
          startOffset = range.start.character + 1,
          endLine = range["end"].line + 1,
          endOffset = range["end"].character + 1,
        },
      },
    }, function(_, result)
      ---@type string[]
      local files = result.body.files
      table.insert(files, 1, "Enter new path...")
      vim.ui.select(files, {
        prompt = "Select move destination:",
        format_item = function(f)
          return vim.fn.fnamemodify(f, ":~:.")
        end,
      }, function(f)
        if f and f:find("^Enter new path") then
          vim.ui.input({
            prompt = "Enter move destination:",
            default = vim.fn.fnamemodify(fname, ":h") .. "/",
            completion = "file",
          }, function(newf)
            return newf and move(newf)
          end)
        elseif f then
          move(f)
        end
      end)
    end)
  end
end

--- Applies a source action to the whole file.
---@param kind string
local function source_action(kind)
  return function()
    vim.lsp.buf.code_action({ apply = true, context = { only = { kind }, diagnostics = {} } })
  end
end

--- Shows the locations a server command returns in Trouble.
---@param command string
---@param arguments any[]
local function open_locations(command, arguments)
  require("trouble").open({ mode = "lsp_command", params = { command = command, arguments = arguments } })
end

---@type vim.lsp.Config
return {
  filetypes = { "javascript", "javascriptreact", "typescript", "typescriptreact", "vue" },
  settings = {
    complete_function_calls = true,
    vtsls = {
      enableMoveToFileCodeAction = true,
      autoUseWorkspaceTsdk = true,
      experimental = {
        maxInlayHintLength = 30,
        completion = {
          enableServerSideFuzzyMatch = true,
        },
      },
      tsserver = {
        maxTsServerMemory = 12288,
        globalPlugins = global_plugins,
      },
    },
    typescript = language_settings,
    javascript = language_settings,
  },
  on_attach = function(client, buf)
    add_move_to_file(client)

    local function map(lhs, rhs, desc)
      vim.keymap.set("n", lhs, rhs, { buf = buf, desc = desc })
    end
    map("gD", function()
      local params = vim.lsp.util.make_position_params(0, client.offset_encoding)
      open_locations("typescript.goToSourceDefinition", { params.textDocument.uri, params.position })
    end, "Goto Source Definition")
    map("gR", function()
      open_locations("typescript.findAllFileReferences", { vim.uri.from_buf(buf) })
    end, "File References")
    map("<leader>cM", source_action("source.addMissingImports.ts"), "Add missing imports")
    map("<leader>cD", source_action("source.fixAll.ts"), "Fix all diagnostics")
    map("<leader>cu", source_action("source.removeUnused.ts"), "Remove unused imports")
    map("<leader>cV", function()
      client:exec_cmd(
        { title = "Select TypeScript Version", command = "typescript.selectTypeScriptVersion" },
        { bufnr = buf }
      )
    end, "Select TS workspace version")
  end,
}
