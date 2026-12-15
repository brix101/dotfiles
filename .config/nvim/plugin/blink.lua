-- Maria's version: https://github.com/MariaSolOs/dotfiles/blob/4f21a12246c172f0ac462050c3257e33b43bbec3/.config/nvim/plugin/blink.lua

require("vim-pack").add({
  { src = "rafamadriz/friendly-snippets", module = false },
  {
    src = "saghen/blink.cmp",
    version = vim.version.range("1.*"), -- releases ship a prebuilt fuzzy matcher
    ---@type blink.cmp.Config
    opts = {
      appearance = {
        nerd_font_variant = "mono",
        kind_icons = require("icons").symbol_kinds,
      },

      signature = {
        enabled = true,
        trigger = {
          show_on_trigger_character = false,
          show_on_insert_on_trigger_character = false,
        },
        window = {
          border = "rounded",
          show_documentation = true,
        },
      },

      completion = {
        accept = {
          auto_brackets = {
            enabled = true,
          },
        },
        menu = {
          border = "rounded",
          max_height = 10,
          draw = {
            columns = {
              { "kind_icon" },
              { "label", "label_description", gap = 1 },
              { "source_name" },
            },
            components = {
              -- Native icon support (no lspkind needed)
              source_name = {
                text = function(ctx)
                  local source_names = {
                    lsp = "[LSP]",
                    buffer = "[Buffer]",
                    path = "[Path]",
                    snippets = "[Snippet]",
                  }
                  return (source_names[ctx.source_name] or "[") .. ctx.source_name .. "]"
                end,
                highlight = "CmpItemMenu",
              },
            },
            treesitter = { "lsp" },
          },
          auto_show = true,
        },
        documentation = {
          auto_show = true,
          auto_show_delay_ms = 200,
          window = {
            border = "rounded",
          },
        },
        list = {
          selection = {
            preselect = function()
              return not require("blink.cmp").snippet_active({ direction = 1 })
            end,
            -- auto_insert = true,
          },
        },
      },

      sources = {
        default = { "lsp", "path", "snippets", "buffer" },
      },

      keymap = {
        preset = "super-tab",
        ["<CR>"] = { "accept", "fallback" },
        ["<C-y>"] = { "accept", "fallback" },
      },
    },
  },
})
