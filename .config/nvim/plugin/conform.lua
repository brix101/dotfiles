-- Maria's version: https://github.com/MariaSolOs/dotfiles/blob/4f21a12246c172f0ac462050c3257e33b43bbec3/.config/nvim/plugin/conform.lua

vim.api.nvim_create_user_command("ConformDisable", function(args)
  if args.bang then
    -- FormatDisable! will disable formatting just for this buffer
    vim.b.disable_autoformat = true
  else
    vim.g.disable_autoformat = true
  end
end, {
  desc = "Disable conform-autoformat-on-save",
  bang = true,
})

vim.api.nvim_create_user_command("ConformEnable", function()
  vim.b.disable_autoformat = false
  vim.g.disable_autoformat = false
end, {
  desc = "Re-enable conform-autoformat-on-save",
})

--- Limits a formatter to files with one of these config files in a parent folder.
---@param config_files string[]
local function project_has(config_files)
  return function(_, ctx)
    return vim.fs.find(config_files, { path = ctx.filename, upward = true, stop = vim.uv.os_homedir() })[1] ~= nil
  end
end

require("vim-pack").add({
  {
    src = "stevearc/conform.nvim",
    ---@type conform.setupOpts
    opts = {
      notify_on_error = false,
      default_format_opts = {
        async = true,
        timeout_ms = 3000,
        lsp_format = "fallback",
      },
      format_on_save = function(buf)
        local manual_only = { c = true, cpp = true }
        if manual_only[vim.bo[buf].filetype] or vim.g.disable_autoformat or vim.b[buf].disable_autoformat then
          return nil
        end
        -- Only a project's own formatter may reformat these on save, not their language server
        local no_server_format = { dockerfile = true, yaml = true }
        local filetype = vim.split(vim.bo[buf].filetype, ".", { plain = true })[1]
        return { timeout_ms = 2500, lsp_format = no_server_format[filetype] and "never" or "fallback" }
      end,
      formatters_by_ft = require("languages").formatters_by_ft(),
      formatters = {
        injected = { options = { ignore_errors = true } },
        oxfmt = { condition = project_has({ ".oxfmtrc.json", ".oxfmtrc.jsonc" }) },
        prettier = {
          condition = project_has({
            ".prettierrc",
            ".prettierrc.json",
            ".prettierrc.js",
            ".prettierrc.cjs",
            ".prettierrc.mjs",
            "prettier.config.js",
            "prettier.config.cjs",
            "prettier.config.mjs",
          }),
        },
        sqlfluff = {
          args = { "format", "--dialect=postgres", "-" },
          cwd = function()
            return vim.fn.getcwd()
          end,
        },
      },
    },
    after = function()
      vim.keymap.set("", "<leader>cF", function()
        require("conform").format({ async = true, lsp_format = "fallback" })
      end, { desc = "Format buffer" })
    end,
  },
})
