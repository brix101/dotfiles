-- Plugins the rest of the config relies on: the theme, the icons and link highlighting.
require("vim-pack").add({
  {
    src = "catppuccin/nvim",
    name = "catppuccin",
    module = "catppuccin",
    opts = {
      lsp_styles = {
        underlines = {
          errors = { "undercurl" },
          hints = { "undercurl" },
          warnings = { "undercurl" },
          information = { "undercurl" },
        },
      },
      integrations = {
        cmp = true,
        flash = true,
        grug_far = true,
        gitsigns = true,
        harpoon = true,
        illuminate = true,
        indent_blankline = { enabled = true },
        lsp_trouble = true,
        mason = true,
        mini = true,
        noice = true,
        treesitter = true,
        treesitter_context = true,
        which_key = true,
      },
    },
    after = function()
      vim.cmd.colorscheme("catppuccin-mocha")
    end,
  },
  {
    src = "nvim-mini/mini.icons",
    opts = {
      file = {
        [".keep"] = { glyph = "󰊢", hl = "MiniIconsGrey" },
        [".go-version"] = { glyph = "", hl = "MiniIconsBlue" },
        [".eslintrc.js"] = { glyph = "󰱺", hl = "MiniIconsYellow" },
        [".node-version"] = { glyph = "", hl = "MiniIconsGreen" },
        [".prettierrc"] = { glyph = "", hl = "MiniIconsPurple" },
        [".yarnrc.yml"] = { glyph = "", hl = "MiniIconsBlue" },
        ["eslint.config.js"] = { glyph = "󰱺", hl = "MiniIconsYellow" },
        ["package.json"] = { glyph = "", hl = "MiniIconsGreen" },
        ["tsconfig.json"] = { glyph = "", hl = "MiniIconsAzure" },
        ["tsconfig.build.json"] = { glyph = "", hl = "MiniIconsAzure" },
        ["yarn.lock"] = { glyph = "", hl = "MiniIconsBlue" },
        ["devcontainer.json"] = { glyph = "", hl = "MiniIconsAzure" },
      },
      filetype = {
        gotmpl = { glyph = "󰟓", hl = "MiniIconsGrey" },
        dotenv = { glyph = "", hl = "MiniIconsYellow" },
      },
    },
    after = function()
      -- Serve plugins that ask for nvim-web-devicons
      require("mini.icons").mock_nvim_web_devicons()
    end,
  },
  -- Underlines links in every file. `gx` opens the one at the cursor (lua/actions.lua).
  -- Maria's version: https://github.com/MariaSolOs/dotfiles/blob/4f21a12246c172f0ac462050c3257e33b43bbec3/.config/nvim/plugin/highlighturl.lua
  {
    src = "itchyny/vim-highlighturl",
    module = false,
    after = function()
      vim.api.nvim_create_autocmd("FileType", {
        group = vim.api.nvim_create_augroup("highlighturl_off", { clear = true }),
        desc = "Keep the pickers' own colors",
        pattern = "fzf",
        command = "call highlighturl#disable_local()",
      })
    end,
  },
})
