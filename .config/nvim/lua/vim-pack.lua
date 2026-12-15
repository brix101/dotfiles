-- Maria's version: https://github.com/MariaSolOs/dotfiles/blob/4f21a12246c172f0ac462050c3257e33b43bbec3/.config/nvim/lua/vim-pack.lua

local M = {}

---@class PackPlugin
---@field src string GitHub repository, as "owner/repo"
---@field name? string Folder name on disk (defaults to the repo name)
---@field version? string|vim.VersionRange Branch, tag, commit or `vim.version.range()`
---@field module? string|false Module to call `setup()` on; false to only install (default: repo name without ".nvim")
---@field opts? table|fun():table Passed to the module's `setup()`
---@field after? fun() Runs after `setup()`: keymaps, toggles

--- Installs (if missing), loads and sets up plugins, in the order given.
--- List a plugin's dependencies before the plugin itself.
---@param plugins PackPlugin[]
function M.add(plugins)
  vim.pack.add(
    vim.tbl_map(function(plugin)
      return { src = "https://github.com/" .. plugin.src, name = plugin.name, version = plugin.version }
    end, plugins),
    { confirm = false }
  )

  for _, plugin in ipairs(plugins) do
    if plugin.module ~= false then
      local module = plugin.module or plugin.src:match("/(.+)$"):gsub("%.nvim$", "")
      local opts = type(plugin.opts) == "function" and plugin.opts() or plugin.opts
      require(module).setup(opts or {})
    end
    if plugin.after then
      plugin.after()
    end
  end
end

--- Runs `callback` after the named plugin is installed or updated (lazy.nvim's `build`).
--- Call it before `add()`, or it misses the first install.
---@param name string
---@param callback fun(path: string)
function M.on_change(name, callback)
  vim.api.nvim_create_autocmd("PackChanged", {
    callback = function(event)
      if event.data.spec.name == name and event.data.kind ~= "delete" then
        callback(event.data.path)
      end
    end,
  })
end

return M
