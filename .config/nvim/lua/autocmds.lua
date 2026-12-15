-- Maria's version: https://github.com/MariaSolOs/dotfiles/blob/4f21a12246c172f0ac462050c3257e33b43bbec3/.config/nvim/lua/autocmds.lua

-- Files marked in filetype.lua
vim.api.nvim_create_autocmd("FileType", {
  group = vim.api.nvim_create_augroup("bigfile", { clear = true }),
  desc = "Disable features in big files",
  pattern = "bigfile",
  callback = function(event)
    vim.notify("Big file: treesitter and language servers are off")
    vim.schedule(function()
      if vim.api.nvim_buf_is_valid(event.buf) then
        vim.bo[event.buf].syntax = vim.filetype.match({ buf = event.buf }) or ""
      end
    end)
  end,
})

vim.api.nvim_create_autocmd("TextYankPost", {
  desc = "Highlight when yanking (copying) text",
  group = vim.api.nvim_create_augroup("highlight_yank", { clear = true }),
  callback = function()
    vim.hl.hl_op()
  end,
})

-- go to last loc when opening a buffer
vim.api.nvim_create_autocmd("BufReadPost", {
  -- group = augroup("last_loc"),
  group = vim.api.nvim_create_augroup("last_loc", { clear = true }),
  callback = function(event)
    local exclude = { "gitcommit" }
    local buf = event.buf
    if vim.tbl_contains(exclude, vim.bo[buf].filetype) or vim.b[buf].lazyvim_last_loc then
      return
    end
    vim.b[buf].lazyvim_last_loc = true
    local mark = vim.api.nvim_buf_get_mark(buf, '"')
    local lcount = vim.api.nvim_buf_line_count(buf)
    if mark[1] > 0 and mark[1] <= lcount then
      pcall(vim.api.nvim_win_set_cursor, 0, mark)
    end
  end,
})

-- Files that may hold secrets or patient data: keep no copy of their text on disk.
-- Undo still works while the file is open.
vim.api.nvim_create_autocmd({ "BufNewFile", "BufReadPre", "BufFilePost", "BufWritePre" }, {
  group = vim.api.nvim_create_augroup("sensitive_files", { clear = true }),
  desc = "No undo history or swap file for sensitive files",
  -- stylua: ignore
  pattern = {
    ".env", ".env.*", "*.env", ".envrc",
    "*.pem", "*.key", "*.p12", "*.pfx", "*.crt", "*.cer", "id_rsa*", "id_ed25519*",
    "*.csv", "*.tsv", "*.sql", "*.log",
    vim.env.HOME .. "/.aws/*", vim.env.HOME .. "/.ssh/*", vim.env.HOME .. "/Downloads/*",
  },
  callback = function(event)
    vim.bo[event.buf].undofile = false
    vim.bo[event.buf].swapfile = false
  end,
})

-- wrap and check for spell in text filetypes
vim.api.nvim_create_autocmd("FileType", {
  group = vim.api.nvim_create_augroup("wrap_spell", { clear = true }),
  pattern = { "text", "plaintex", "typst", "gitcommit", "markdown" },
  callback = function()
    vim.opt_local.wrap = true
    vim.opt_local.spell = true
  end,
})

-- Auto create dir when saving a file, in case some intermediate directory does not exist
-- vim.api.nvim_create_autocmd({ "BufWritePre" }, {
--   group = vim.api.nvim_create_augroup("auto_create_dir", { clear = true }),
--   callback = function(event)
--     if event.match:match("^%w%w+:[\\/][\\/]") then
--       return
--     end
--     local file = vim.uv.fs_realpath(event.match) or event.match
--     vim.fn.mkdir(vim.fn.fnamemodify(file, ":p:h"), "p")
--   end,
-- })

-- open help in vertical split
vim.api.nvim_create_autocmd("FileType", {
  pattern = "help",
  command = "wincmd L",
})

-- auto resize splits when the terminal's window is resized
vim.api.nvim_create_autocmd("VimResized", {
  command = "wincmd =",
})

-- no auto continue comments on new line
vim.api.nvim_create_autocmd("FileType", {
  group = vim.api.nvim_create_augroup("no_auto_comment", {}),
  callback = function()
    vim.opt_local.formatoptions:remove({ "c", "r", "o" })
  end,
})

vim.api.nvim_create_autocmd("FileType", {
  group = vim.api.nvim_create_augroup("close_with_q", { clear = true }),
  desc = "Close with q",
  pattern = { "git", "help", "man", "qf", "scratch" },
  callback = function(event)
    -- A help file you are writing is a normal file
    if event.match ~= "help" or not vim.bo[event.buf].modifiable then
      vim.keymap.set("n", "q", "<cmd>quit<cr>", { buf = event.buf, desc = "Close Window" })
    end
  end,
})

-- Relative line numbers only in the active window, and not while typing text or a command
local line_numbers = vim.api.nvim_create_augroup("toggle_line_numbers", { clear = true })
vim.api.nvim_create_autocmd({ "BufEnter", "FocusGained", "InsertLeave", "CmdlineLeave", "WinEnter" }, {
  group = line_numbers,
  callback = function()
    if vim.wo.number and not vim.startswith(vim.api.nvim_get_mode().mode, "i") then
      vim.wo.relativenumber = true
    end
  end,
})
vim.api.nvim_create_autocmd({ "BufLeave", "FocusLost", "InsertEnter", "CmdlineEnter", "WinLeave" }, {
  group = line_numbers,
  callback = function(event)
    if vim.wo.number then
      vim.wo.relativenumber = false
    end
    -- Otherwise the numbers only change after the first key of the command
    if event.event == "CmdlineEnter" and not vim.list_contains({ "@", "-" }, vim.v.event.cmdtype) then
      vim.cmd.redraw()
    end
  end,
})

-- lsp progress via ui2 progress messages
-- local lsp_progress_titles = {} ---@type table<string, string>
--
-- vim.api.nvim_create_autocmd("LspProgress", {
--   group = vim.api.nvim_create_augroup("LspProgressEcho", { clear = true }),
--   callback = function(ev)
--     local client = vim.lsp.get_client_by_id(ev.data.client_id)
--     local value = ev.data.params.value
--     if not client or type(value) ~= "table" then
--       return
--     end
--
--     local key = ("%s:%s"):format(client.id, ev.data.params.token)
--     if value.kind == "begin" then
--       lsp_progress_titles[key] = value.title
--     end
--     local done = value.kind == "end"
--     local title = ("[%s] %s"):format(client.name, lsp_progress_titles[key] or "")
--     if done then
--       lsp_progress_titles[key] = nil
--     end
--
--     vim.api.nvim_echo({ { value.message or (done and "done" or "") } }, false, {
--       id = "lsp-progress-" .. key,
--       kind = "progress",
--       source = "vim.lsp",
--       title = title,
--       status = done and "success" or "running",
--       percent = value.percentage,
--     })
--   end,
-- })
