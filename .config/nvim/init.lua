-- Maria's version: https://github.com/MariaSolOs/dotfiles/blob/4f21a12246c172f0ac462050c3257e33b43bbec3/.config/nvim/init.lua
-- The links are pinned to the commit this config was copied from. What Maria changed since:
-- https://github.com/MariaSolOs/dotfiles/compare/4f21a12246c172f0ac462050c3257e33b43bbec3...main
--
-- Neovim config built on the built-in plugin manager (`:help vim.pack`).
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
require("commands")
require("marks")
require("core")
require("lsp")
require("lsp-progress")

-- The new message and command-line UI (experimental): no more "Press ENTER" prompts
-- Notifications show in the corner and go away by themselves; <leader>n lists the past ones
require("vim._core.ui2").enable({
  msg = { targets = { default = "cmd", echomsg = "msg", echoerr = "msg", progress = "cmd" } },
})
vim.opt.messagesopt:append("timeout:4000")
require("message-window")

-- Drop notifications that are only noise
local filtered_messages = { "No information available" }
local notify = vim.notify
---@diagnostic disable-next-line: duplicate-set-field
vim.notify = function(message, level, opts)
  if not vim.list_contains(filtered_messages, message) then
    notify(message, level, opts)
  end
end
