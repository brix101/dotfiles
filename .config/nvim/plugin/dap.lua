-- Maria's version: https://github.com/MariaSolOs/dotfiles/blob/4f21a12246c172f0ac462050c3257e33b43bbec3/.config/nvim/plugin/dap.lua
--
-- Debugging. `<leader>db` sets a breakpoint and `<leader>dt` debugs the test at the cursor
-- (lua/debug-test.lua): Jest, Rust and Zig.
local icons = require("icons")

require("vim-pack").add({
  {
    src = "mfussenegger/nvim-dap",
    module = false,
    after = function()
      local dap = require("dap")

      dap.adapters.lldb = function(callback)
        callback(require("debug-test").lldb_adapter())
      end
      dap.adapters["pwa-node"] = {
        type = "server",
        host = "localhost",
        port = "${port}",
        executable = { command = "js-debug-adapter", args = { "${port}" } },
      }

      vim.api.nvim_set_hl(0, "DapStoppedLine", { default = true, link = "Visual" })
      for name, sign in pairs({
        Breakpoint = { "●", "DiagnosticError" },
        BreakpointCondition = { "◆", "DiagnosticError" },
        BreakpointRejected = { "○", "DiagnosticWarn" },
        LogPoint = { "◇", "DiagnosticInfo" },
        Stopped = { icons.arrows.right, "DiagnosticWarn", "DapStoppedLine" },
      }) do
        vim.fn.sign_define("Dap" .. name, { text = sign[1], texthl = sign[2], linehl = sign[3] or "" })
      end

      local function map(keys, action, desc)
        for _, key in ipairs(type(keys) == "table" and keys or { keys }) do
          vim.keymap.set("n", key, action, { desc = desc })
        end
      end

      map("<leader>dt", function()
        require("debug-test").run()
      end, "Debug Test at Cursor")
      map("<leader>db", dap.toggle_breakpoint, "Toggle Breakpoint")
      map("<leader>dB", function()
        vim.ui.input({ prompt = "Stop only when: " }, function(condition)
          if condition and condition ~= "" then
            dap.set_breakpoint(condition)
          end
        end)
      end, "Conditional Breakpoint")
      map("<leader>dX", dap.clear_breakpoints, "Clear All Breakpoints")
      map("<leader>dl", dap.run_last, "Debug Last Again")
      map("<leader>dq", function()
        if dap.session() then
          dap.terminate()
        end
        require("dap-view").close(true)
      end, "Stop Debugging and Close")
      map("<leader>dr", dap.run_to_cursor, "Run to Cursor")

      map({ "<F5>", "<leader>dc" }, dap.continue, "Continue")
      map({ "<F10>", "<leader>do" }, dap.step_over, "Step Over")
      map({ "<F11>", "<leader>di" }, dap.step_into, "Step Into")
      map({ "<F12>", "<leader>dO" }, dap.step_out, "Step Out")
      -- To step many times: `<leader>d<space>`, then only `o`, `i`, `c`... until `<esc>`
      map("<leader>d<space>", function()
        require("which-key").show({ keys = "<leader>d", loop = true })
      end, "Keep This Menu Open")
    end,
  },
  {
    src = "igorlfs/nvim-dap-view",
    version = vim.version.range("1.*"),
    module = "dap-view",
    opts = {
      winbar = {
        sections = { "scopes", "watches", "breakpoints", "threads", "exceptions", "repl" },
        default_section = "scopes",
      },
      -- Shows each variable's value next to the code
      virtual_text = {
        enabled = true,
        position = "eol",
        format = function(variable)
          if (variable.type or ""):lower() == "function" then
            return
          end
          local value = variable.value:gsub("%s+", " ")
          return " " .. (vim.fn.strchars(value) > 60 and vim.fn.strcharpart(value, 0, 60) .. "…" or value)
        end,
      },
      -- Opens with a debug session and closes after it, but keeps the test's output
      auto_toggle = "keep_terminal",
    },
    after = function()
      vim.keymap.set("n", "<leader>dp", function()
        require("dap-view").toggle(true)
      end, { desc = "Toggle Debug Panel" })
      vim.keymap.set({ "n", "x" }, "<leader>dk", function()
        require("dap-view").hover()
      end, { desc = "Show Value at Cursor" })
    end,
  },
})
