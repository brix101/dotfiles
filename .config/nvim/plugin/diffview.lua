-- Maria's version: https://github.com/MariaSolOs/dotfiles/blob/4f21a12246c172f0ac462050c3257e33b43bbec3/.config/nvim/plugin/diffview.lua
--
-- Side-by-side diffs, file history and merge conflicts. Press `?` inside it for its keys.
local icons = require("icons")

--- Runs a Diffview command, or closes Diffview when this tab already shows it.
---@param command string
local function toggle(command)
  return function()
    vim.cmd(require("diffview.lib").get_current_view() and "DiffviewClose" or command)
  end
end

--- Shows everything this branch changed, compared with the branch it will merge into: the
--- remote's default branch, or the one you type when that isn't known.
local function review_branch()
  if require("diffview.lib").get_current_view() then
    vim.cmd("DiffviewClose")
    return
  end

  ---@param base string?
  local function open(base)
    if not base or base == "" then
      return
    end
    if vim.system({ "git", "rev-parse", "--verify", "--quiet", base .. "^{commit}" }):wait().code ~= 0 then
      vim.notify("No branch called " .. base .. " here", vim.log.levels.ERROR)
      return
    end
    -- The right side is the real file, so the language servers work there
    vim.cmd.DiffviewOpen({ args = { base .. "...HEAD", "--imply-local" } })
  end

  local result = vim.system({ "git", "rev-parse", "--abbrev-ref", "origin/HEAD" }, { text = true }):wait()
  if result.code == 0 then
    open(vim.trim(result.stdout))
  else
    vim.ui.input({ prompt = "Compare with branch: ", default = "origin/main" }, open)
  end
end

require("vim-pack").add({
  {
    src = "sindrets/diffview.nvim",
    module = "diffview",
    opts = function()
      local actions = require("diffview.actions")
      require("diffview.ui.panel").Panel.default_config_float.border = "rounded"

      return {
        default_args = { DiffviewFileHistory = { "%" } },
        icons = { folder_closed = icons.symbol_kinds.Folder, folder_open = "󰝰" },
        signs = { fold_closed = icons.arrows.right, fold_open = icons.arrows.down, done = "" },
        hooks = {
          diff_buf_read = function(buf)
            require("which-key").add({ { "<leader>G", group = "conflicts", buffer = buf } })
          end,
        },
        -- stylua: ignore start
        keymaps = {
            -- Only the keys below
            disable_defaults = true,
            view = {
                { "n", "<tab>",      actions.select_next_entry,             { desc = "Open the diff for the next file" } },
                { "n", "<s-tab>",    actions.select_prev_entry,             { desc = "Open the diff for the previous file" } },
                { "n", "[x",         actions.prev_conflict,                 { desc = "Merge-tool: jump to the previous conflict" } },
                { "n", "]x",         actions.next_conflict,                 { desc = "Merge-tool: jump to the next conflict" } },
                { "n", "gf",         actions.goto_file_tab,                 { desc = "Open the file in a new tabpage" } },
                { "n", "<leader>Go", actions.conflict_choose("ours"),       { desc = "Choose the OURS version of a conflict" } },
                { "n", "<leader>Gt", actions.conflict_choose("theirs"),     { desc = "Choose the THEIRS version of a conflict" } },
                { "n", "<leader>Gb", actions.conflict_choose("base"),       { desc = "Choose the BASE version of a conflict" } },
                { "n", "<leader>Ga", actions.conflict_choose("all"),        { desc = "Choose all the versions of a conflict" } },
                { "n", "<leader>Gd", actions.conflict_choose("none"),       { desc = "Delete the conflict region" } },
                { "n", "<leader>GO", actions.conflict_choose_all("ours"),   { desc = "Choose the OURS version of a conflict for the whole file" } },
                { "n", "<leader>GT", actions.conflict_choose_all("theirs"), { desc = "Choose the THEIRS version of a conflict for the whole file" } },
                { "n", "<leader>GB", actions.conflict_choose_all("base"),   { desc = "Choose the BASE version of a conflict for the whole file" } },
                unpack(actions.compat.fold_cmds),
            },
            diff2 = {
                { "n", "?", actions.help({ "view", "diff2" }), { desc = "Open the help panel" } },
            },
            diff3 = {
                { "n", "?", actions.help({ "view", "diff3" }), { desc = "Open the help panel" } },
            },
            file_panel = {
                { "n", "q", "<cmd>DiffviewClose<cr>", { desc = "Close Diffview" } },
                { "n", "j",          actions.next_entry,                    { desc = "Bring the cursor to the next file entry" } },
                { "n", "k",          actions.prev_entry,                    { desc = "Bring the cursor to the previous file entry" } },
                { "n", "<cr>",       actions.select_entry,                  { desc = "Open the diff for the selected entry" } },
                { "n", "s",          actions.toggle_stage_entry,            { desc = "Stage / unstage the selected entry" } },
                { "n", "S",          actions.stage_all,                     { desc = "Stage all entries" } },
                { "n", "U",          actions.unstage_all,                   { desc = "Unstage all entries" } },
                { "n", "X",          actions.restore_entry,                 { desc = "Restore entry to the state on the left side" } },
                { "n", "L",          actions.open_commit_log,               { desc = "Open the commit log panel" } },
                { "n", "gf",         actions.goto_file_tab,                 { desc = "Open the file in a new tabpage" } },
                { "n", "za",         actions.toggle_fold,                   { desc = "Toggle fold" } },
                { "n", "zR",         actions.open_all_folds,                { desc = "Expand all folds" } },
                { "n", "zM",         actions.close_all_folds,               { desc = "Collapse all folds" } },
                { "n", "<c-b>",      actions.scroll_view(-0.25),            { desc = "Scroll the view up" } },
                { "n", "<c-f>",      actions.scroll_view(0.25),             { desc = "Scroll the view down" } },
                { "n", "<tab>",      actions.select_next_entry,             { desc = "Open the diff for the next file" } },
                { "n", "<s-tab>",    actions.select_prev_entry,             { desc = "Open the diff for the previous file" } },
                { "n", "i",          actions.listing_style,                 { desc = "Toggle between \"list\" and \"tree\" views" } },
                { "n", "[x",         actions.prev_conflict,                 { desc = "Go to the previous conflict" } },
                { "n", "]x",         actions.next_conflict,                 { desc = "Go to the next conflict" } },
                { "n", "?",          actions.help("file_panel"),            { desc = "Open the help panel" } },
                { "n", "<leader>GO", actions.conflict_choose_all("ours"),   { desc = "Choose the OURS version of a conflict for the whole file" } },
                { "n", "<leader>GT", actions.conflict_choose_all("theirs"), { desc = "Choose the THEIRS version of a conflict for the whole file" } },
                { "n", "<leader>GB", actions.conflict_choose_all("base"),   { desc = "Choose the BASE version of a conflict for the whole file" } },
                { "n", "<leader>GA", actions.conflict_choose_all("all"),    { desc = "Choose all the versions of a conflict for the whole file" } },
                { "n", "<leader>GD", actions.conflict_choose_all("none"),   { desc = "Delete the conflict region for the whole file" } },
            },
            file_history_panel = {
                { "n", "q", "<cmd>DiffviewClose<cr>", { desc = "Close Diffview" } },
                { "n", "!",         actions.options,                    { desc = "Open the option panel" } },
                { "n", "<leader>d", actions.open_in_diffview,           { desc = "Open the entry under the cursor in a diffview" } },
                { "n", "y",         actions.copy_hash,                  { desc = "Copy the commit hash of the entry under the cursor" } },
                { "n", "L",         actions.open_commit_log,            { desc = "Show commit details" } },
                { "n", "X",         actions.restore_entry,              { desc = "Restore file to the state from the selected entry" } },
                { "n", "za",        actions.toggle_fold,                { desc = "Toggle fold" } },
                { "n", "zR",        actions.open_all_folds,             { desc = "Expand all folds" } },
                { "n", "zM",        actions.close_all_folds,            { desc = "Collapse all folds" } },
                { "n", "j",         actions.next_entry,                 { desc = "Bring the cursor to the next file entry" } },
                { "n", "k",         actions.prev_entry,                 { desc = "Bring the cursor to the previous file entry" } },
                { "n", "<cr>",      actions.select_entry,               { desc = "Open the diff for the selected entry" } },
                { "n", "<c-b>",     actions.scroll_view(-0.25),         { desc = "Scroll the view up" } },
                { "n", "<c-f>",     actions.scroll_view(0.25),          { desc = "Scroll the view down" } },
                { "n", "<tab>",     actions.select_next_entry,          { desc = "Open the diff for the next file" } },
                { "n", "<s-tab>",   actions.select_prev_entry,          { desc = "Open the diff for the previous file" } },
                { "n", "gf",        actions.goto_file_tab,              { desc = "Open the file in a new tabpage" } },
                { "n", "?",         actions.help("file_history_panel"), { desc = "Open the help panel" } },
            },
            option_panel = {
                { "n", "<tab>", actions.select_entry,         { desc = "Change the current option" } },
                { "n", "q",     actions.close,                { desc = "Close the panel" } },
                { "n", "?",     actions.help("option_panel"), { desc = "Open the help panel" } },
            },
            help_panel = {
                { "n", "q", actions.close, { desc = "Close help menu" } },
            },
        },
        -- stylua: ignore end
      }
    end,
    after = function()
      vim.keymap.set("n", "<leader>gd", toggle("DiffviewOpen"), { desc = "Diff View" })
      vim.keymap.set("n", "<leader>gD", review_branch, { desc = "Review Branch" })
      vim.keymap.set("n", "<leader>gf", toggle("DiffviewFileHistory"), { desc = "File History" })
    end,
  },
})
