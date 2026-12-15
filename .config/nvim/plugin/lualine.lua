-- Maria's version: https://github.com/MariaSolOs/dotfiles/blob/4f21a12246c172f0ac462050c3257e33b43bbec3/.config/nvim/lua/statusline.lua

local icons = require("icons")

--- Tasks the language servers are working on, oldest first.
---@type { client_id: integer, token: string|integer, text: string }[]
local lsp_tasks = {}

vim.api.nvim_create_autocmd("LspProgress", {
  group = vim.api.nvim_create_augroup("lualine_lsp_progress", { clear = true }),
  pattern = { "begin", "end" },
  desc = "Track LSP progress for the statusline",
  callback = function(event)
    local client_id, params = event.data.client_id, event.data.params

    if params.value.kind == "begin" then
      local client = vim.lsp.get_client_by_id(client_id)
      if client then
        table.insert(lsp_tasks, {
          client_id = client_id,
          token = params.token,
          text = ("%s %s  %s..."):format(icons.misc.progress, client.name, params.value.title),
        })
      end
    else
      lsp_tasks = vim.tbl_filter(function(task)
        return task.client_id ~= client_id or task.token ~= params.token
      end, lsp_tasks)
    end
    require("lualine").refresh()
  end,
})

--- The latest LSP task still running.
---@return string
local function lsp_progress_component()
  -- Drop tasks of servers that stopped without finishing them
  lsp_tasks = vim.tbl_filter(function(task)
    return vim.lsp.get_client_by_id(task.client_id) ~= nil
  end, lsp_tasks)

  local task = lsp_tasks[#lsp_tasks]
  -- Avoid noisy messages while typing
  if not task or vim.startswith(vim.api.nvim_get_mode().mode, "i") then
    return ""
  end
  return (task.text:gsub("%%", "%%%%")) -- "%" is special in a statusline
end

require("vim-pack").add({
  {
    src = "nvim-lualine/lualine.nvim",
    opts = function()
      local harpoon = require("harpoon")

      local function truncate_branch_name(branch)
        if not branch or branch == "" then
          return ""
        end

        -- Match the branch name to the specified format
        local user, team, ticket_number = string.match(branch, "^(%w+)/(%w+)%-(%d+)")

        -- If the branch name matches the format, display {user}/{team}-{ticket_number}, otherwise display the full branch name
        if ticket_number then
          return user .. "/" .. team .. "-" .. ticket_number
        else
          return branch
        end
      end

      local vcs_cache = { result = nil, cwd = nil }

      local function get_vcs_info()
        local cwd = vim.fn.getcwd()
        if vcs_cache.cwd == cwd and vcs_cache.result then
          return vcs_cache.result
        end

        local branch = vim.fn.system("git branch --show-current 2>/dev/null"):gsub("%s+$", "")
        if vim.v.shell_error == 0 and branch ~= "" then
          vcs_cache = { result = truncate_branch_name(branch), cwd = cwd }
          return vcs_cache.result
        end

        vcs_cache = { result = "", cwd = cwd }
        return ""
      end

      vim.api.nvim_create_autocmd({ "DirChanged", "BufEnter", "FocusGained" }, {
        callback = function()
          vcs_cache = { result = nil, cwd = nil }
        end,
      })

      local function harpoon_component()
        local list = harpoon:list()
        local total_marks = list:length()
        if total_marks == 0 then
          return ""
        end

        local current_file = vim.api.nvim_buf_get_name(0)
        local current_index = "—"

        for i, item in ipairs(list.items) do
          if item and item.value then
            local mark_path = vim.fn.fnamemodify(item.value, ":p")

            if mark_path == current_file then
              current_index = tostring(i)
              break
            end
          end
        end

        return string.format("%s %s/%d", icons.misc.harpoon, current_index, total_marks)
      end

      return {
        options = {
          theme = "auto",
          globalstatus = true,
          -- component_separators = { left = "|", right = "|" },
          section_separators = { left = "█", right = "█" },
        },
        sections = {
          lualine_a = { "mode" },
          lualine_b = {
            { get_vcs_info, icon = icons.git.branch },
            harpoon_component,
            {
              "diff",
              source = function()
                local gitsigns = vim.b.gitsigns_status_dict
                if gitsigns then
                  return {
                    added = gitsigns.added or 0,
                    modified = gitsigns.changed or 0,
                    removed = gitsigns.removed or 0,
                  }
                end
              end,
            },
            {
              "diagnostics",
              symbols = {
                error = icons.diagnostics.ERROR .. " ",
                warn = icons.diagnostics.WARN .. " ",
                info = icons.diagnostics.INFO .. " ",
                hint = icons.diagnostics.HINT .. " ",
              },
            },
          },
          lualine_c = {
            { "filename", path = 1 },
          },
          lualine_x = { lsp_progress_component },
          lualine_y = {
            { "filetype" },
          },
          lualine_z = {
            { "progress", separator = " ", padding = { left = 1, right = 0 } },
            { "location", padding = { left = 0, right = 1 } },
          },
        },
        extensions = { "oil", "trouble" },
      }
    end,
  },
})
