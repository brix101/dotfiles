-- Maria's version: https://github.com/MariaSolOs/dotfiles/blob/4f21a12246c172f0ac462050c3257e33b43bbec3/.config/nvim/lsp/eslint.lua

---@type vim.lsp.Config
return {
  cmd = { "vscode-eslint-language-server", "--stdio", "--max-old-space-size=12288" },
  settings = { workingDirectories = { mode = "auto" }, format = false },
}
