-- Maria's version: https://github.com/MariaSolOs/dotfiles/blob/4f21a12246c172f0ac462050c3257e33b43bbec3/.config/nvim/lua/icons.lua
--
-- Icons shared across the config. Icons for file types belong to mini.icons (lua/core.lua).
local M = {}

--- Diagnostic severities.
M.diagnostics = {
  ERROR = "",
  WARN = "",
  HINT = "",
  INFO = "",
}

--- For folding.
M.arrows = {
  right = "",
  left = "",
  up = "",
  down = "",
}

--- Git branch and sign column.
M.git = {
  branch = "",
  changed_line = "▎",
  deleted_line = "",
}

--- LSP symbol kinds.
M.symbol_kinds = {
  Array = "󰅪",
  Class = "",
  Color = "󰏘",
  Constant = "󰏿",
  Constructor = "",
  Enum = "",
  EnumMember = "",
  Event = "",
  Field = "󰜢",
  File = "󰈙",
  Folder = "󰉋",
  Function = "󰆧",
  Interface = "",
  Keyword = "󰌋",
  Method = "󰆧",
  Module = "",
  Operator = "󰆕",
  Property = "󰜢",
  Reference = "󰈇",
  Snippet = "",
  Struct = "",
  Text = "",
  TypeParameter = "",
  Unit = "",
  Value = "",
  Variable = "󰀫",
}

--- LSP symbol kinds, in the completion menu and the symbol picker.
M.symbol_kinds = {
  Class = "󱡠",
  Color = "󰏘",
  Constant = "󰏿",
  Constructor = "󰒓",
  Enum = "󰦨",
  EnumMember = "󰦨",
  Event = "󱐋",
  Field = "󰜢",
  File = "󰈔",
  Folder = "󰉋",
  Function = "󰊕",
  Interface = "󱡠",
  Keyword = "󰻾",
  Method = "󰊕",
  Module = "󰅩",
  Operator = "󰪚",
  Property = "󰖷",
  Reference = "󰬲",
  Snippet = "󱄽",
  Struct = "󱡠",
  Text = "󰉿",
  TypeParameter = "󰬛",
  Unit = "󰪚",
  Value = "󰦨",
  Variable = "󰆦",
}

--- Shared icons that don't really fit into a category.
M.misc = {
  dot = "●",
  harpoon = "󱡅",
  obsidian = "󰍪",
  progress = "󱥸",
  rename = "󰁕",
  bug = "",
  dashed_bar = "┊",
  ellipsis = "…",
  git = "",
  palette = "󰏘",
  robot = "󰚩",
  search = "",
  terminal = "",
  toolbox = "󰦬",
  vertical_bar = "│",
}

return M
