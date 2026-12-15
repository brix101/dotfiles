-- Installs language servers and formatters.
require("vim-pack").add({ { src = "mason-org/mason.nvim" } })

local tools = require("languages").list("tools")

vim.keymap.set("n", "<leader>cm", "<cmd>Mason<cr>", { desc = "Mason" })

local registry = require("mason-registry")

local missing = vim.tbl_filter(function(tool)
  return not registry.is_installed(tool)
end, tools)

if #missing > 0 then
  -- Attach a server to open files as soon as it is installed
  registry:on("package:install:success", function()
    vim.schedule(function()
      vim.cmd("silent! doautoall nvim.lsp.enable FileType")
    end)
  end)

  registry.refresh(function()
    for _, tool in ipairs(missing) do
      registry.get_package(tool):install()
    end
  end)
end
