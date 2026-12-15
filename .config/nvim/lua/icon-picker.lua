-- Searches Nerd Font icons and emoji by name: Enter inserts one at the cursor, Ctrl-Y copies it.
-- The lists are downloaded the first time, and kept in the cache folder.
local M = {}

local sources = {
  {
    name = "nerd-fonts",
    url = "https://raw.githubusercontent.com/ryanoasis/nerd-fonts/master/glyphnames.json",
    to_line = function(name, info)
      return name ~= "METADATA" and ("%s  %s"):format(info.char, name) or nil
    end,
  },
  {
    name = "emoji",
    url = "https://raw.githubusercontent.com/muan/unicode-emoji-json/main/data-by-emoji.json",
    to_line = function(emoji, info)
      return ("%s  %s (%s)"):format(emoji, info.name, info.group)
    end,
  },
}

--- Reads one list from the cache, downloading it first if needed.
---@param source { name: string, url: string, to_line: fun(key: string, info: table): string? }
---@return string[]
local function read_icons(source)
  local cache = vim.fs.joinpath(vim.fn.stdpath("cache"), "icon-picker", source.name .. ".txt")
  if vim.uv.fs_stat(cache) then
    return vim.fn.readfile(cache)
  end

  vim.notify("Downloading the " .. source.name .. " list")
  local result = vim.system({ "curl", "-fsSL", "--max-time", "30", source.url }, { text = true }):wait()
  local ok, icons = pcall(vim.json.decode, result.stdout)
  if result.code ~= 0 or not ok then
    vim.notify("Could not download the " .. source.name .. " list: " .. vim.trim(result.stderr), vim.log.levels.ERROR)
    return {}
  end

  local lines = {}
  for key, info in pairs(icons) do
    table.insert(lines, source.to_line(key, info))
  end
  table.sort(lines, function(a, b)
    return a:match("  (.+)$") < b:match("  (.+)$")
  end)
  vim.fn.mkdir(vim.fs.dirname(cache), "p")
  vim.fn.writefile(lines, cache)
  return lines
end

function M.open()
  local lines = {}
  for _, source in ipairs(sources) do
    vim.list_extend(lines, read_icons(source))
  end

  --- Runs `callback` with the chosen icon.
  ---@param callback fun(icon: string)
  local function with_icon(callback)
    return function(selected)
      local icon = selected[1] and selected[1]:match("^(.-)  ")
      if icon then
        callback(icon)
      end
    end
  end

  require("fzf-lua").fzf_exec(lines, {
    prompt = "Icons> ",
    winopts = { height = 0.5, width = 0.4 },
    actions = {
      ["enter"] = with_icon(function(icon)
        vim.api.nvim_put({ icon }, "c", true, true)
      end),
      ["ctrl-y"] = with_icon(function(icon)
        vim.fn.setreg("+", icon)
        vim.notify("Copied " .. icon)
      end),
    },
  })
end

return M
