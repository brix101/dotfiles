-- Opens lazygit in a floating terminal, which closes when you quit lazygit.
local M = {}

--- Your own lazygit config, if any, then lazygit.yml from this folder.
local function config_files()
  local files = { vim.fs.joinpath(vim.fn.stdpath("config"), "lazygit.yml") }
  local folder = vim.trim(vim.system({ "lazygit", "--print-config-dir" }, { text = true }):wait().stdout or "")
  local own_config = vim.fs.joinpath(folder, "config.yml")
  if folder ~= "" and vim.uv.fs_stat(own_config) then
    table.insert(files, 1, own_config)
  end
  return table.concat(files, ",")
end

---@param args? string[] Extra arguments for lazygit
---@param cwd? string
function M.open(args, cwd)
  if vim.fn.executable("lazygit") == 0 then
    vim.notify("lazygit is not installed", vim.log.levels.ERROR)
    return
  end

  local height, width = math.floor(vim.o.lines * 0.9), math.floor(vim.o.columns * 0.9)
  local buf = vim.api.nvim_create_buf(false, true)
  vim.bo[buf].bufhidden = "wipe"
  local win = vim.api.nvim_open_win(buf, true, {
    relative = "editor",
    height = height,
    width = width,
    row = math.floor((vim.o.lines - height) / 2) - 1,
    col = math.floor((vim.o.columns - width) / 2),
    style = "minimal",
    border = "rounded",
  })

  vim.fn.jobstart(vim.list_extend({ "lazygit" }, args or {}), {
    term = true,
    cwd = cwd,
    env = { LG_CONFIG_FILE = config_files() },
    on_exit = function()
      if vim.api.nvim_win_is_valid(win) then
        vim.api.nvim_win_close(win, true)
      end
      vim.cmd.checktime() -- Reload files lazygit changed
    end,
  })
  vim.cmd.startinsert()
end

--- The commits that changed the current file.
function M.file_log()
  local file = vim.api.nvim_buf_get_name(0)
  if vim.bo.buftype ~= "" or not vim.uv.fs_stat(file) then
    vim.notify("This buffer is not a file", vim.log.levels.WARN)
    return
  end
  M.open({ "-f", file }, vim.fs.dirname(file))
end

return M
