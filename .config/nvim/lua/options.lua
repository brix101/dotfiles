-- Maria's version: https://github.com/MariaSolOs/dotfiles/blob/4f21a12246c172f0ac462050c3257e33b43bbec3/.config/nvim/lua/settings.lua

local icons = require("icons")

local opt = vim.opt

-- Set before any plugin or keymap uses <leader>
vim.g.mapleader = " "
vim.g.maplocalleader = " "

-- Lines and columns
opt.number = true
opt.relativenumber = true -- Only in the active window, see lua/autocmds.lua
opt.cursorline = true
opt.colorcolumn = "80"
opt.signcolumn = "yes" -- Always there, so the text doesn't shift
opt.scrolloff = 8
opt.sidescrolloff = 8
opt.smoothscroll = true

-- Long lines
opt.wrap = false
opt.linebreak = true -- When wrapping is on, break at words

-- Indentation
opt.expandtab = true
opt.shiftwidth = 2
opt.tabstop = 2
opt.shiftround = true -- Indent to a multiple of shiftwidth
opt.smartindent = true

-- Search
opt.ignorecase = true
opt.smartcase = true -- Match case when the search has capitals

-- Folds
opt.foldlevel = 99 -- Start with everything open
opt.foldtext = "" -- Keep the first line's own colors

-- Windows
opt.splitbelow = true
opt.splitright = true
opt.splitkeep = "screen" -- Keep the text still when a split opens or closes
opt.winminwidth = 5

-- Look
opt.termguicolors = true
opt.laststatus = 3 -- One statusline for all windows
opt.showmode = false -- The statusline shows it
opt.ruler = false -- The statusline shows the position too
opt.list = true -- Show tabs and trailing spaces
opt.conceallevel = 1 -- Hide markup such as Markdown's ** (needed by obsidian.nvim)
opt.fillchars = {
  foldopen = icons.arrows.down,
  foldclose = icons.arrows.right,
  foldsep = " ",
  diff = "╱",
  eob = " ",
}

-- Menus and messages
opt.pumblend = 10 -- Slightly see-through
opt.pumheight = 10
opt.wildmode = "longest:full,full" -- First Tab completes the common part, the next ones cycle
opt.shortmess:append("Wc") -- No "written" or completion messages

-- Editing
opt.mouse = "a"
opt.clipboard = vim.env.SSH_CONNECTION and "" or "unnamedplus" -- Over SSH, Neovim's own OSC 52 copying is used
opt.virtualedit = "block" -- Visual block can go past the end of a line
opt.jumpoptions = "view" -- Restore the scroll position when jumping back

-- Saving, undo and sessions
opt.autowrite = true -- Save when switching files with commands such as :next or :make
opt.confirm = true -- Ask about unsaved changes instead of failing
opt.undofile = true
opt.undodir = vim.env.HOME .. "/.vim/undodir"
opt.undolevels = 10000
opt.shada = { "!", "'100", "<0", "s10", "h", "r/tmp/", "r/private/" } -- The default, but <0 keeps copied text off the disk
opt.sessionoptions = { "buffers", "curdir", "tabpages", "winsize", "help", "globals", "skiprtp", "folds" }

-- Timing, in milliseconds
opt.timeoutlen = 300 -- Show which-key sooner
opt.updatetime = 200 -- How long to pause before words are highlighted
