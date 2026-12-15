-- Maria's versions:
-- https://github.com/MariaSolOs/dotfiles/blob/4f21a12246c172f0ac462050c3257e33b43bbec3/.config/nvim/plugin/markdown-preview.lua
-- https://github.com/MariaSolOs/dotfiles/blob/4f21a12246c172f0ac462050c3257e33b43bbec3/.config/nvim/plugin/nvim-ts-autotag.lua
-- https://github.com/MariaSolOs/dotfiles/blob/4f21a12246c172f0ac462050c3257e33b43bbec3/.config/nvim/plugin/schemastore.lua
--
-- Plugins that serve a single language. Servers, parsers, tools and formatters are in
-- lua/languages.lua.
local pack = require("vim-pack")
local map = vim.keymap.set

--- Runs `callback` for each buffer of the given filetypes.
---@param filetypes string|string[]
---@param callback fun(buf: integer)
local function on_file_type(filetypes, callback)
  vim.api.nvim_create_autocmd("FileType", {
    group = vim.api.nvim_create_augroup("languages", { clear = false }),
    pattern = filetypes,
    callback = function(event)
      callback(event.buf)
    end,
  })
end

-- C and C++
pack.add({
  {
    src = "p00f/clangd_extensions.nvim",
    opts = {
      inlay_hints = {
        inline = false,
      },
      ast = {
        --These require codicons (https://github.com/microsoft/vscode-codicons)
        role_icons = {
          type = "",
          declaration = "",
          expression = "",
          specifier = "",
          statement = "",
          ["template argument"] = "",
        },
        kind_icons = {
          Compound = "",
          Recovery = "",
          TranslationUnit = "",
          PackExpansion = "",
          TemplateTypeParm = "",
          TemplateTemplateParm = "",
          TemplateParamObject = "",
        },
      },
    },
  },
})
on_file_type({ "c", "cpp" }, function(buf)
  map("n", "<leader>ch", "<cmd>LspClangdSwitchSourceHeader<cr>", { buf = buf, desc = "Switch Source/Header (C/C++)" })
end)

-- HTML, JSX, Vue, Svelte, Astro: close and rename tags
pack.add({ { src = "windwp/nvim-ts-autotag" } })

-- JSON and YAML schemas (after/lsp/jsonls.lua, after/lsp/yamlls.lua)
pack.add({ { src = "b0o/SchemaStore.nvim", module = false } })

-- Markdown
pack.on_change("markdown-preview.nvim", function(path)
  vim.system({ "./install.sh" }, { cwd = path .. "/app" })
end)
pack.add({
  { src = "iamcco/markdown-preview.nvim", module = false },
  {
    src = "MeanderingProgrammer/render-markdown.nvim",
    opts = {
      code = {
        sign = false,
        width = "block",
        right_pad = 1,
      },
      heading = {
        sign = false,
        icons = {},
      },
      checkbox = {
        enabled = false,
      },
    },
    after = function()
      local render = require("render-markdown")
      require("toggle")("<leader>um", "rendered Markdown", render.get, render.set)
    end,
  },
})
on_file_type("markdown", function(buf)
  map("n", "<leader>cp", "<cmd>MarkdownPreviewToggle<cr>", { buf = buf, desc = "Markdown Preview" })
end)

-- Python
pack.add({
  {
    src = "linux-cultist/venv-selector.nvim",
    module = "venv-selector",
    opts = { options = { notify_user_on_venv_activation = true, override_notify = false } },
  },
})
on_file_type("python", function(buf)
  map("n", "<leader>cv", "<cmd>VenvSelect<cr>", { buf = buf, desc = "Select VirtualEnv" })
end)

-- Rust. rust-analyzer comes from rustup (`rustup component add rust-analyzer`), not Mason,
-- so it always matches the toolchain. rustaceanvim starts it, so it isn't in lua/languages.lua.
vim.g.rustaceanvim = {
  -- For `<leader>dt` (lua/debug-test.lua)
  dap = {
    adapter = function()
      return require("debug-test").lldb_adapter()
    end,
    -- The default runs the test in a terminal, where this debugger times out
    configuration = { name = "Rust", type = "lldb", request = "launch", stopOnEntry = false },
  },
  server = {
    capabilities = require("blink.cmp").get_lsp_capabilities(),
    on_attach = function(_, buf)
      vim.keymap.set("n", "<leader>cR", function()
        vim.cmd.RustLsp("codeAction")
      end, { desc = "Code Action (Rust)", buf = buf })
      vim.keymap.set("n", "<leader>ce", function()
        vim.cmd.RustLsp("explainError")
      end, { desc = "Explain Error (Rust)", buf = buf })
      vim.keymap.set("n", "<leader>cE", function()
        vim.cmd.RustLsp("expandMacro")
      end, { desc = "Expand Macro (Rust)", buf = buf })
    end,
    default_settings = {
      -- rust-analyzer language server configuration
      ["rust-analyzer"] = {
        cargo = {
          allFeatures = true,
          loadOutDirsFromCheck = true,
          buildScripts = {
            enable = true,
          },
        },
        -- Run clippy on save
        checkOnSave = true,
        check = {
          command = "clippy",
        },
        diagnostics = {
          enable = true,
        },
        procMacro = {
          enable = true,
        },
        files = {
          exclude = {
            ".direnv",
            ".git",
            ".jj",
            ".github",
            ".gitlab",
            "bin",
            "node_modules",
            "target",
            "venv",
            ".venv",
          },
          -- Avoid Roots Scanned hanging, see https://github.com/rust-lang/rust-analyzer/issues/12613#issuecomment-2096386344
          watcher = "client",
        },
      },
    },
  },
}
pack.add({
  { src = "mrcjkb/rustaceanvim", version = vim.version.range("^9"), module = false },
  {
    src = "Saecki/crates.nvim",
    module = "crates",
    opts = {
      completion = {
        crates = {
          enabled = true,
        },
      },
      lsp = {
        enabled = true,
        actions = true,
        completion = true,
        hover = true,
      },
    },
  },
})
