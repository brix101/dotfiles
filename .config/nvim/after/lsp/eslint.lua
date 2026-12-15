-- Maria's version: https://github.com/MariaSolOs/dotfiles/blob/main/.config/nvim/lsp/eslint.lua

---@type vim.lsp.Config
return {
  cmd = { "vscode-eslint-language-server", "--stdio", "--max-old-space-size=12288" },
  settings = { workingDirectories = { mode = "auto" }, format = false },
}
