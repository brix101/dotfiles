-- Maria's version: https://github.com/MariaSolOs/dotfiles/blob/4f21a12246c172f0ac462050c3257e33b43bbec3/.config/nvim/filetype.lua

local max_size = 1.5 * 1024 * 1024
local max_average_line = 1000 -- Minified files: small, but with very long lines

vim.filetype.add({
  pattern = {
    -- The Docker Compose server only runs on this filetype
    [".*/docker%-compose[^/]*%.ya?ml"] = "yaml.docker-compose",
    [".*/compose[^/]*%.ya?ml"] = "yaml.docker-compose",
    -- Treesitter and the language servers skip this filetype. lua/autocmds.lua keeps its syntax colors.
    [".*"] = function(path, buf)
      if not path or not buf or vim.bo[buf].filetype == "bigfile" or path ~= vim.api.nvim_buf_get_name(buf) then
        return nil
      end
      local size = vim.fn.getfsize(path)
      local lines = vim.api.nvim_buf_line_count(buf)
      if size > max_size or (size - lines) / lines > max_average_line then
        return "bigfile"
      end
    end,
  },
})
