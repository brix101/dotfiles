-- Maria's version: https://github.com/MariaSolOs/dotfiles/blob/main/.config/nvim/init.lua
--
-- Neovim config built on the built-in plugin manager (`:help vim.pack`).
-- Run it with: NVIM_APPNAME=nvim-pack nvim
--
-- init.lua             core settings, then the plugins everything else relies on
-- plugin/*.lua         one file per plugin, loaded by Neovim in alphabetical order
-- lua/languages.lua    every language: servers, parsers, tools, formatters
-- after/lsp/*.lua      your settings for a language server
vim.loader.enable()

-- Project folders, listed by the project picker (<leader>fp)
vim.g.projects_dir = vim.env.HOME .. "/Code"
vim.g.personal_projects_dir = vim.env.HOME .. "/Desktop/code"

require("options")
require("keymaps")
require("autocmds")
require("core")
require("lsp")

-- The new message and command-line UI (experimental): no more "Press ENTER" prompts
require("vim._core.ui2").enable({})
