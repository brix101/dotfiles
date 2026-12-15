local map = vim.keymap.set

--- Moves the current note to the Trash, after asking.
local function delete_note()
  local path = vim.api.nvim_buf_get_name(0)
  if path == "" or vim.fn.filereadable(path) == 0 then
    vim.notify("No file to delete", vim.log.levels.WARN)
    return
  end
  local name = vim.fn.fnamemodify(path, ":t")
  if vim.fn.confirm("Move " .. name .. " to Trash?", "&Yes\n&No", 2) ~= 1 then
    return
  end
  -- macOS ships /usr/bin/trash (14+), which moves files to ~/.Trash with "Put Back" support
  local result = vim.system({ "trash", path }):wait()
  if result.code ~= 0 then
    vim.notify("Failed to trash " .. name .. ": " .. vim.trim(result.stderr or ""), vim.log.levels.ERROR)
    return
  end
  require("mini.bufremove").delete(0, true)
  vim.notify("Moved " .. name .. " to Trash")
end

require("vim-pack").add({
  {
    src = "obsidian-nvim/obsidian.nvim",
    version = vim.version.range("*"), -- latest release
    ---@type obsidian.config
    opts = {
      legacy_commands = false, -- this will be removed in 4.0.0
      -- Put new notes in "<vault>/notes" instead of the current buffer's directory
      notes_subdir = "notes",
      new_notes_location = "notes_subdir",
      -- Human-readable slug filenames, e.g. "My Note" -> "my-note.md"
      note_id_func = function(title, path)
        return require("obsidian.builtin").title_id(title, path)
      end,
      picker = {
        name = "fzf-lua",
      },
      templates = {
        folder = "templates",
        date_format = "%Y-%m-%d",
        time_format = "%H:%M",
      },
      workspaces = {
        {
          name = "work",
          path = "~/vaults/work",
        },
        {
          name = "personal",
          path = "~/vaults/personal",
        },
      },
      daily_notes = {
        enabled = true,
        folder = "daily",
        date_format = "YYYY-MM (MMM)/YYYY-MM-DD",
        default_tags = { "journal", "daily" },
        template = "daily.md",
      },
    },
    after = function()
      map("n", "<leader>on", "<cmd>Obsidian new<cr>", { desc = "Obsidian: New note" })
      map("n", "<leader>oo", "<cmd>Obsidian quick_switch<cr>", { desc = "Obsidian: Quick switch" })
      map("n", "<leader>os", "<cmd>Obsidian search<cr>", { desc = "Obsidian: Search" })
      map("n", "<leader>od", "<cmd>Obsidian today<cr>", { desc = "Obsidian: Today" })
      map("n", "<leader>oy", "<cmd>Obsidian yesterday<cr>", { desc = "Obsidian: Yesterday" })
      map("n", "<leader>ot", "<cmd>Obsidian tomorrow<cr>", { desc = "Obsidian: Tomorrow" })
      map("n", "<leader>ow", "<cmd>Obsidian workspace<cr>", { desc = "Obsidian: Switch workspace" })
      map("n", "<leader>ob", "<cmd>Obsidian backlinks<cr>", { desc = "Obsidian: Backlinks" })
      map("n", "<leader>oc", "<cmd>Obsidian toc<cr>", { desc = "Obsidian: Table of contents" })
      map("n", "<leader>of", "<cmd>Obsidian follow_link<cr>", { desc = "Obsidian: Follow link" })
      map("n", "<leader>oT", "<cmd>Obsidian template<cr>", { desc = "Obsidian: Insert template" })
      map("n", "<leader>oN", "<cmd>Obsidian new_from_template<cr>", { desc = "Obsidian: New note from template" })
      map("n", "<leader>oD", delete_note, { desc = "Obsidian: Delete note" })
    end,
  },
})

-- Push ~/vaults to GitHub a little after the last save in a vault.
-- Debounced: every save restarts a 2-minute timer, so one editing session
-- becomes one commit. ~/vaults/backup.sh is also run daily by launchd.
local backup_timer = nil
local function schedule_vault_backup()
  if backup_timer then
    backup_timer:stop()
    backup_timer:close()
  end
  backup_timer = vim.uv.new_timer()
  backup_timer:start(
    2 * 60 * 1000,
    0,
    vim.schedule_wrap(function()
      backup_timer:close()
      backup_timer = nil
      -- progress message (ui2): one id, updated from running to success/failed
      local msg_id = "obsidian.vault-backup"
      local title = "Vault backup"
      vim.api.nvim_echo({ { "pushing to GitHub..." } }, false, {
        id = msg_id,
        kind = "progress",
        source = "obsidian",
        title = title,
        status = "running",
      })
      vim.system({ "zsh", vim.fn.expand("~/vaults/backup.sh") }, {}, function(result)
        vim.schedule(function()
          if result.code == 0 then
            vim.api.nvim_echo({ { "pushed" } }, false, {
              id = msg_id,
              kind = "progress",
              source = "obsidian",
              title = title,
              status = "success",
            })
          else
            vim.api.nvim_echo({ { "failed, see ~/vaults/backup.log" } }, false, {
              id = msg_id,
              kind = "progress",
              source = "obsidian",
              title = title,
              status = "failed",
            })
          end
        end)
      end)
    end)
  )
end

vim.api.nvim_create_autocmd("BufWritePost", {
  pattern = vim.fn.expand("~/vaults") .. "/*",
  desc = "Back up the Obsidian vaults to GitHub after saving a note",
  callback = schedule_vault_backup,
})

vim.api.nvim_create_autocmd("User", {
  pattern = "ObsidianNoteEnter",
  desc = "Disable render-markdown when entering an Obsidian note",
  callback = function()
    vim.cmd("RenderMarkdown disable")
  end,
})
