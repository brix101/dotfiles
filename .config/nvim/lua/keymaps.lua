-- Maria's version: https://github.com/MariaSolOs/dotfiles/blob/4f21a12246c172f0ac462050c3257e33b43bbec3/.config/nvim/lua/keymaps.lua

local actions = require("actions")

local set = vim.keymap.set

-- TIP: Disable arrow keys in normal mode
set("n", "<left>", '<cmd>echo "Use h to move left!!"<CR>')
set("n", "<right>", '<cmd>echo "Use l to move right!!"<CR>')
set("n", "<up>", '<cmd>echo "Use k to move up!!"<CR>')
set("n", "<down>", '<cmd>echo "Use j to move down!!"<CR>')

-- better up/down
set({ "n", "x" }, "j", "v:count == 0 ? 'gj' : 'j'", { desc = "Down", expr = true, silent = true })
set({ "n", "x" }, "k", "v:count == 0 ? 'gk' : 'k'", { desc = "Up", expr = true, silent = true })

-- Keep the cursor centered
set("n", "<C-d>", "<C-d>zz", { desc = "Scroll Down" })
set("n", "<C-u>", "<C-u>zz", { desc = "Scroll Up" })
set("n", "n", "nzzzv", { desc = "Next Result" })
set("n", "N", "Nzzzv", { desc = "Previous Result" })

set("n", "U", "<C-r>", { desc = "Redo" })

-- <C-h/j/k/l> window/pane navigation lives in plugin/smart-splits.lua

-- Move Lines
set("n", "<A-j>", "<cmd>execute 'move .+' . v:count1<cr>==", { desc = "Move Down" })
set("n", "<A-k>", "<cmd>execute 'move .-' . (v:count1 + 1)<cr>==", { desc = "Move Up" })
set("i", "<A-j>", "<esc><cmd>m .+1<cr>==gi", { desc = "Move Down" })
set("i", "<A-k>", "<esc><cmd>m .-2<cr>==gi", { desc = "Move Up" })
set("v", "<A-k>", ":<C-u>execute \"'<,'>move '<-\" . (v:count1 + 1)<cr>gv=gv", { desc = "Move Up" })
set("v", "<A-j>", ":<C-u>execute \"'<,'>move '>+\" . v:count1<cr>gv=gv", { desc = "Move Down" })

-- Save and Quit
set("n", "<leader>ws", "<cmd>w<cr>", { silent = false, desc = "Save current buffer" })
set("n", "<leader>qq", "<cmd>q<cr>", { silent = false, desc = "Quit all" })

-- Clear search on escape
set("n", "<Esc>", function()
  vim.cmd.nohlsearch()
end, { desc = "Clear hlsearch" })

-- stylua: ignore start
set("n", "<leader>.", function() require("scratch").toggle() end, { desc = "Toggle Scratch Note" })
set("n", "<leader>S", function() require("scratch").select() end, { desc = "Select Scratch Note" })
set("n", "<leader>gg", function() require("lazygit").open() end, { desc = "Lazygit" })
set("n", "<leader>gl", function() require("lazygit").open({ "log" }) end, { desc = "Lazygit Log (cwd)" })
set("n", "<leader>gF", function() require("lazygit").file_log() end, { desc = "Lazygit Current File History" })
-- stylua: ignore end

-- Debugging: `:lua dd(value)` prints it, `:lua bt()` prints the call stack
_G.dd = vim.print
_G.bt = function()
  vim.print(debug.traceback())
end

local toggle = require("toggle")
toggle("<leader>us", "spelling", function()
  return vim.wo.spell
end, function(enabled)
  vim.wo.spell = enabled
end)
toggle("<leader>ud", "diagnostics", vim.diagnostic.is_enabled, vim.diagnostic.enable)
toggle("<leader>ut", "treesitter highlighting", function()
  return vim.treesitter.highlighter.active[vim.api.nvim_get_current_buf()] ~= nil
end, function(enabled)
  vim.treesitter[enabled and "start" or "stop"]()
end)

set("n", "<leader>n", "<cmd>messages<cr>", { desc = "Message History" })

-- Separate from <Esc>, so leaving a mode or clearing a search keeps the extra cursors
set("n", "<C-q>", function()
  vim.api.nvim_buf_clear_namespace(0, vim.api.nvim_create_namespace("nvim.multicursor"), 0, -1)
end, { desc = "Clear multicursors" })

-- Insert Mode --
set("i", "jj", "<esc>", { desc = "Exit insert mode (jj)" })
set("i", "JJ", "<esc>", { desc = "Exit insert mode (JJ)" })
set("i", "jk", "<esc>", { desc = "Exit insert mode (jk)" })

-- diagnostic
local diagnostic_goto = function(next, severity)
  return function()
    vim.diagnostic.jump({
      count = (next and 1 or -1) * vim.v.count1,
      severity = severity and vim.diagnostic.severity[severity] or nil,
      on_jump = function(_, buf)
        vim.diagnostic.open_float({ bufnr = buf, scope = "cursor", border = "rounded", focus = false })
      end,
    })
  end
end
local open_float = function()
  vim.diagnostic.open_float({ border = "rounded" })
end

set("n", "gx", actions.open_link, { desc = "Open Link" })

set("n", "<leader>dd", open_float, { desc = "Line Diagnostics" })
set("n", "<leader>cd", actions.copy_line_diagnostics_to_clipboard, { desc = "Copy Line Diagnostics" })
set("n", "]d", diagnostic_goto(true), { desc = "Next Diagnostic" })
set("n", "[d", diagnostic_goto(false), { desc = "Prev Diagnostic" })
set("n", "]e", diagnostic_goto(true, "ERROR"), { desc = "Next Error" })
set("n", "[e", diagnostic_goto(false, "ERROR"), { desc = "Prev Error" })
set("n", "]w", diagnostic_goto(true, "WARN"), { desc = "Next Warning" })
set("n", "[w", diagnostic_goto(false, "WARN"), { desc = "Prev Warning" })

-- better indenting
set("v", "<", "<gv")
set("v", ">", ">gv")

set("n", "<leader>-", "<C-W>s", { desc = "Split Window Below", remap = true })
set("n", "<leader>/", "<C-W>v", { desc = "Split Window Right", remap = true })
set("n", "<leader>wd", "<C-W>c", { desc = "Delete Window", remap = true })
