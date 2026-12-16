-- Maria's version: https://github.com/MariaSolOs/dotfiles/blob/4f21a12246c172f0ac462050c3257e33b43bbec3/.config/nvim/plugin/fzf-lua.lua
--
-- The pickers: files, grep, git, search, and `vim.ui.select`. The LSP ones are mapped in lua/lsp.lua.
local icons = require("icons")

-- Use fzf-lua for `vim.ui.select` (code actions and other choices), in a small window
---@diagnostic disable-next-line: duplicate-set-field
vim.ui.select = function(items, opts, on_choice)
  local ui_select = require("fzf-lua.providers.ui_select")
  if not ui_select.is_registered() then
    ui_select.register(function(ui_opts)
      if ui_opts.kind == "color_presentation" then
        ui_opts.winopts = { relative = "cursor", height = 0.35, width = 0.3 }
      else
        ui_opts.winopts = { height = 0.5, width = 0.4 }
      end
      if ui_opts.kind then
        ui_opts.winopts.title = (" %s "):format(ui_opts.kind)
      end
      if ui_opts.prompt and not vim.endswith(ui_opts.prompt, " ") then
        ui_opts.prompt = ui_opts.prompt .. " "
      end
      -- Typing an item's number puts that item first, instead of the shortest text
      ui_opts.fzf_opts = { ["--tiebreak"] = "begin,index" }
      return ui_opts
    end)
  end

  -- Don't open a picker with nothing to pick
  if #items > 0 then
    return vim.ui.select(items, opts, on_choice)
  end
end

--- Lists the projects in the folders set in init.lua, and the dotfiles. Choosing one moves there and restores its
--- session, or opens the file picker when it has none.
local function pick_project()
  local markers = { ".git", "package.json", "Makefile", "build.zig", "Cargo.toml", "go.mod" }
  local projects = { "~/.dotfiles" }
  for _, root in ipairs({ vim.g.projects_dir, vim.g.personal_projects_dir }) do
    for name, kind in vim.fs.dir(root) do
      local path = vim.fs.joinpath(root, name)
      local is_project = kind == "directory"
        and vim.iter(markers):any(function(marker)
          return vim.uv.fs_stat(vim.fs.joinpath(path, marker)) ~= nil
        end)
      if is_project then
        table.insert(projects, vim.fn.fnamemodify(path, ":~"))
      end
    end
  end
  table.sort(projects)

  --- Moves to the chosen project, then runs `callback`.
  ---@param callback fun()
  local function enter(callback)
    return function(selected)
      if selected[1] then
        vim.fn.chdir(vim.fn.expand(selected[1]))
        callback()
      end
    end
  end

  require("fzf-lua").fzf_exec(projects, {
    prompt = "Projects> ",
    winopts = { height = 0.5, width = 0.4 },
    actions = {
      ["enter"] = enter(function()
        local persistence = require("persistence")
        if vim.uv.fs_stat(persistence.current()) or vim.uv.fs_stat(persistence.current({ branch = false })) then
          persistence.load()
        else
          require("fzf-lua").files()
        end
      end),
      ["ctrl-g"] = enter(function()
        require("fzf-lua").live_grep()
      end),
    },
  })
end

require("vim-pack").add({
  {
    src = "ibhagwan/fzf-lua",
    opts = function()
      local actions = require("fzf-lua.actions")
      return {
        { "border-fused", "hide" },
        -- Blend in with the editor
        fzf_colors = {
          bg = { "bg", "Normal" },
          gutter = { "bg", "Normal" },
          info = { "fg", "Conditional" },
          scrollbar = { "bg", "Normal" },
          separator = { "fg", "Comment" },
        },
        fzf_opts = {
          ["--info"] = "default",
          ["--layout"] = "reverse-list",
        },
        keymap = {
          builtin = {
            ["<C-/>"] = "toggle-help",
            ["<C-a>"] = "toggle-fullscreen",
            ["<C-i>"] = "toggle-preview",
          },
          fzf = {
            ["alt-s"] = "toggle",
            ["alt-a"] = "toggle-all",
            ["ctrl-i"] = "toggle-preview",
          },
        },
        winopts = {
          height = 0.8,
          width = 0.8,
          row = 0.5,
          col = 0.5,
          preview = {
            scrollbar = false,
            layout = "flex", -- Beside the list, or above it when Neovim is under 120 columns wide
            flip_columns = 120,
            horizontal = "right:55%",
            vertical = "up:40%",
          },
        },
        defaults = { git_icons = false },
        previewers = { codeaction = { toggle_behavior = "extend" } },
        grep = {
          hidden = true,
          header_prefix = icons.misc.search .. " ",
          rg_opts = '--column --line-number --no-heading --color=always --smart-case --max-columns=4096 -g "!.git" -e',
          -- `text -- flags` passes the flags to ripgrep, e.g. `useState -- -g *.tsx`
          rg_glob_fn = function(query, opts)
            local regex, flags = query:match(("^(.*)%s(.*)$"):format(opts.glob_separator))
            return (regex or query), flags
          end,
        },
        helptags = { actions = { ["enter"] = actions.help_vert } },
        lsp = {
          symbols = { symbol_icons = icons.symbol_kinds },
          code_actions = {
            winopts = {
              width = 70,
              height = 20,
              relative = "cursor",
              preview = { hidden = true, layout = "vertical", vertical = "down:50%" },
            },
          },
        },
        diagnostics = {
          multiline = 1, -- No dashed line between items
          diag_icons = {
            icons.diagnostics.ERROR,
            icons.diagnostics.WARN,
            icons.diagnostics.INFO,
            icons.diagnostics.HINT,
          },
          actions = {
            ["ctrl-e"] = {
              fn = function(_, opts)
                opts.severity_only = not opts.severity_only and vim.diagnostic.severity.ERROR or nil
                require("fzf-lua").resume(opts)
              end,
              noclose = true,
              desc = "toggle-all-only-errors",
              header = function(opts)
                return opts.severity_only and "show all" or "show only errors"
              end,
            },
          },
        },
        oldfiles = { include_current_session = true },
      }
    end,
    after = function()
      local fzf = require("fzf-lua")
      local map = vim.keymap.set

      -- stylua: ignore start
      -- find
      map("n", "<leader>ff", fzf.files, { desc = "Find Files" })
      map("n", "<leader>fr", function() fzf.oldfiles({ cwd_only = true }) end, { desc = "Recent" })
      map("n", "<leader>fc", function() fzf.files({ cwd = vim.fn.stdpath("config") }) end, { desc = "Find Config File" })
      map("n", "<leader>fp", pick_project, { desc = "Find Project" })
      map("n", "<leader>fB", fzf.buffers, { desc = "Buffers" })
      map("n", "<leader>fd", fzf.lsp_document_diagnostics, { desc = "Document Diagnostics" })
      map("n", "<leader>fh", fzf.help_tags, { desc = "Help" })
      map("n", "<leader>f<", fzf.resume, { desc = "Resume Last Picker" })
      -- git
      map("n", "<leader>gc", fzf.git_commits, { desc = "Git Log" })
      map("n", "<leader>gs", fzf.git_status, { desc = "Git Status" })
      -- search
      map("n", "<leader>sg", fzf.live_grep, { desc = "Grep" })
      map("n", "<leader>sw", fzf.grep_cword, { desc = "Word Under Cursor" })
      map("x", "<leader>sw", fzf.grep_visual, { desc = "Visual Selection" })
      map("n", '<leader>s"', fzf.registers, { desc = "Registers" })
      map("n", "<leader>s/", fzf.search_history, { desc = "Search History" })
      map("n", "<leader>si", function() require("icon-picker").open() end, { desc = "Icons" })
      map("n", "<leader>sk", fzf.keymaps, { desc = "Keymaps" })
      map("n", "<leader>sM", fzf.manpages, { desc = "Man Pages" })
      map("n", "<leader>sm", fzf.marks, { desc = "Marks" })
      map("n", "<leader>su", fzf.undotree, { desc = "Undotree" })
      map("n", "z=", fzf.spell_suggest, { desc = "Spelling Suggestions" })
      -- stylua: ignore end

      map("i", "<C-x><C-f>", function()
        fzf.complete_path({ winopts = { height = 0.4, width = 0.5, relative = "cursor" } })
      end, { desc = "Fuzzy Complete Path" })

      map({ "n", "x" }, "<leader>fb", function()
        local opts = {
          winopts = {
            -- Plain text for the matches, without syntax colors
            treesitter = {
              enabled = false,
              fzf_colors = { ["fg"] = { "fg", "CursorLine" }, ["bg"] = { "bg", "Normal" } },
            },
          },
          fzf_opts = { ["--layout"] = "reverse" },
        }
        -- Only blines can search inside a selection (https://github.com/ibhagwan/fzf-lua/issues/2051)
        if vim.startswith(vim.api.nvim_get_mode().mode, "n") then
          fzf.lgrep_curbuf(opts)
        else
          fzf.blines(opts)
        end
      end, { desc = "Search Current Buffer" })
    end,
  },
})
