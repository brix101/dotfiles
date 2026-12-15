-- Notes that are saved by themselves: one per folder, git branch and file type. A count opens
-- another one (`2<leader>.`). Uses the files and names snacks.nvim did, so older notes still open.
local M = {}

local root = vim.fs.joinpath(vim.fn.stdpath("data"), "scratch")

--- Opens a note in a floating window, or closes it when it is already open.
---@param file string
---@param filetype string
local function toggle_note(file, filetype)
  local buf = vim.fn.bufadd(file)
  local open_win = vim.fn.bufwinid(buf)
  if open_win ~= -1 then
    vim.api.nvim_win_close(open_win, false)
    return
  end

  vim.fn.bufload(buf)
  vim.bo[buf].buflisted = false
  vim.bo[buf].bufhidden = "hide"
  vim.bo[buf].swapfile = false
  local height, width = math.min(30, vim.o.lines - 6), math.min(100, vim.o.columns - 4)
  vim.api.nvim_open_win(buf, true, {
    relative = "editor",
    height = height,
    width = width,
    row = math.floor((vim.o.lines - height) / 2) - 1,
    col = math.floor((vim.o.columns - width) / 2),
    border = "rounded",
    title = (" Scratch: %s "):format(filetype),
    title_pos = "center",
  })
  if vim.bo[buf].filetype ~= filetype then
    vim.bo[buf].filetype = filetype
  end
  vim.keymap.set("n", "q", "<cmd>close<cr>", { buf = buf, desc = "Close Note" })

  local function save()
    if vim.api.nvim_buf_is_loaded(buf) then
      vim.api.nvim_buf_call(buf, function()
        vim.cmd("silent! noautocmd update")
      end)
    end
  end
  local group = vim.api.nvim_create_augroup("scratch_" .. buf, { clear = true })
  vim.api.nvim_create_autocmd("BufHidden", { group = group, buf = buf, callback = save })
  vim.api.nvim_create_autocmd("VimLeavePre", { group = group, callback = save })
end

--- Toggles the note for this folder, branch and file type.
function M.toggle()
  local filetype = vim.bo.buftype == "" and vim.bo.filetype ~= "" and vim.bo.filetype or "markdown"
  local note = { name = "Scratch", ft = filetype, count = vim.v.count1, cwd = vim.fs.normalize(assert(vim.uv.cwd())) }
  if vim.uv.fs_stat(".git") then
    local branch = vim.trim(vim.system({ "git", "branch", "--show-current" }, { text = true }):wait().stdout or "")
    note.branch = branch ~= "" and branch or nil
  end

  local current = vim.api.nvim_buf_get_name(0)
  if vim.startswith(current, root .. "/") then
    toggle_note(current, filetype) -- Already in a note: close it
    return
  end

  local key = { note.name, tostring(note.count), note.cwd, note.branch }
  note.file = ("%s/%s.%s"):format(root, vim.fn.sha256(table.concat(key, "|")):sub(1, 8), filetype)
  vim.fn.mkdir(root, "p")
  if not vim.uv.fs_stat(note.file .. ".meta") then
    vim.fn.writefile({ vim.json.encode(note) }, note.file .. ".meta")
  end
  toggle_note(note.file, filetype)
end

--- Lists every note, last changed first.
function M.select()
  local notes = {}
  for name in vim.fs.dir(root) do
    local file = vim.fs.joinpath(root, (name:gsub("%.meta$", "")))
    local stat = vim.endswith(name, ".meta") and vim.uv.fs_stat(file)
    if stat then
      local ok, note = pcall(vim.json.decode, table.concat(vim.fn.readfile(file .. ".meta"), "\n"))
      if ok then
        table.insert(notes, { file = file, note = note, changed = stat.mtime.sec })
      end
    end
  end
  table.sort(notes, function(a, b)
    return a.changed > b.changed
  end)
  if #notes == 0 then
    vim.notify("No scratch notes yet")
    return
  end

  vim.ui.select(notes, {
    prompt = "Scratch notes",
    format_item = function(item)
      local note = item.note
      local folder = vim.fn.fnamemodify(note.cwd or "", ":~")
      local branch = note.branch and (" (%s)"):format(note.branch) or ""
      return ("%s  %s  %s%s"):format(os.date("%Y-%m-%d", item.changed), note.ft, folder, branch)
    end,
  }, function(item)
    if item then
      toggle_note(item.file, item.note.ft)
    end
  end)
end

return M
