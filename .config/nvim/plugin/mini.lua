-- Maria's version: https://github.com/MariaSolOs/dotfiles/blob/4f21a12246c172f0ac462050c3257e33b43bbec3/.config/nvim/plugin/miniai.lua
--
-- Labels for the mini.ai text objects, shown by which-key
local text_objects = {
  [" "] = "whitespace",
  ['"'] = '" string',
  ["'"] = "' string",
  ["("] = "() block",
  [")"] = "() block with ws",
  ["<"] = "<> block",
  [">"] = "<> block with ws",
  ["?"] = "user prompt",
  ["U"] = "use/call without dot",
  ["["] = "[] block",
  ["]"] = "[] block with ws",
  ["_"] = "underscore",
  ["`"] = "` string",
  ["a"] = "argument",
  ["b"] = ")]} block",
  ["c"] = "class",
  ["d"] = "digit(s)",
  ["e"] = "CamelCase / snake_case",
  ["f"] = "function",
  ["g"] = "entire file",
  ["o"] = "block, conditional, loop",
  ["q"] = "quote `\"'",
  ["t"] = "tag",
  ["u"] = "use/call",
  ["{"] = "{} block",
  ["}"] = "{} block with ws",
}

--- mini.ai text object for the entire buffer; `i` skips blank lines at the start and end.
--- Ported from LazyVim.mini.ai_buffer
---@param ai_type "a"|"i"
local function entire_buffer(ai_type)
  local start_line, end_line = 1, vim.fn.line("$")
  if ai_type == "i" then
    local first_nonblank, last_nonblank = vim.fn.nextnonblank(start_line), vim.fn.prevnonblank(end_line)
    -- Do nothing for buffer with all blanks
    if first_nonblank == 0 or last_nonblank == 0 then
      return { from = { line = start_line, col = 1 } }
    end
    start_line, end_line = first_nonblank, last_nonblank
  end

  local to_col = math.max(vim.fn.getline(end_line):len(), 1)
  return { from = { line = start_line, col = 1 }, to = { line = end_line, col = to_col } }
end

--- Maps every mini.ai text object as a full key (`af`, `inq`), with its label.
--- By default mini.ai maps bare `a`/`i` and reads the next key itself. which-key
--- doesn't open a group on a mapped key until 'timeoutlen' passes, so its popup
--- would only show when typing slowly.
local function map_text_objects()
  -- mini.ai also accepts any digit or punctuation (`i*`, `a/`): keep those, unlabelled
  local objects = vim.deepcopy(text_objects)
  for byte = 32, 126 do
    local id = string.char(byte)
    if id:match("[%d%p]") and not objects[id] then
      objects[id] = "which_key_ignore"
    end
  end

  local special = { [" "] = "<Space>", ["<"] = "<lt>", ["|"] = "<Bar>", ["\\"] = "<Bslash>" }
  for _, prefix in ipairs({ "a", "i", "an", "in", "al", "il" }) do
    for id, desc in pairs(objects) do
      local key = special[id] or id
      vim.keymap.set({ "x", "o" }, prefix .. key, "<Plug>(mini-ai-" .. prefix .. ")" .. key, {
        remap = true,
        desc = desc,
      })
    end
  end
end

require("vim-pack").add({
  {
    src = "nvim-mini/mini.ai",
    opts = function()
      local ai = require("mini.ai")
      return {
        n_lines = 500,
        custom_textobjects = {
          o = ai.gen_spec.treesitter({ -- code block
            a = { "@block.outer", "@conditional.outer", "@loop.outer" },
            i = { "@block.inner", "@conditional.inner", "@loop.inner" },
          }),
          f = ai.gen_spec.treesitter({ a = "@function.outer", i = "@function.inner" }), -- function
          c = ai.gen_spec.treesitter({ a = "@class.outer", i = "@class.inner" }), -- class
          t = { "<([%p%w]-)%f[^<%w][^<>]->.-</%1>", "^<.->().*()</[^/]->$" }, -- tags
          d = { "%f[%d]%d+" }, -- digits
          e = { -- Word with case
            { "%u[%l%d]+%f[^%l%d]", "%f[%S][%l%d]+%f[^%l%d]", "%f[%P][%l%d]+%f[^%l%d]", "^[%l%d]+%f[^%l%d]" },
            "^().*()$",
          },
          g = entire_buffer, -- entire file
          u = ai.gen_spec.function_call(), -- u for "Usage"
          U = ai.gen_spec.function_call({ name_pattern = "[%w_]" }), -- without dot in function name
        },
        mappings = {
          around = "<Plug>(mini-ai-a)",
          inside = "<Plug>(mini-ai-i)",
          around_next = "<Plug>(mini-ai-an)",
          inside_next = "<Plug>(mini-ai-in)",
          around_last = "<Plug>(mini-ai-al)",
          inside_last = "<Plug>(mini-ai-il)",
        },
      }
    end,
    after = map_text_objects,
  },
  -- Puts the arguments or items in brackets on separate lines, or back on one
  { src = "nvim-mini/mini.splitjoin", opts = { mappings = { toggle = "<leader>cj" } } },
  -- Closes a buffer but keeps its window
  {
    src = "nvim-mini/mini.bufremove",
    after = function()
      vim.keymap.set("n", "<leader>bd", function()
        require("mini.bufremove").delete(0, false)
      end, { desc = "Delete Buffer" })
    end,
  },
  {
    src = "nvim-mini/mini.pairs",
    opts = { modes = { insert = true, command = true, terminal = false } },
  },
  {
    src = "nvim-mini/mini.surround",
    opts = {
      mappings = {
        add = "gsa", -- Add surrounding in Normal and Visual modes
        delete = "gsd", -- Delete surrounding
        find = "gsf", -- Find surrounding (to the right)
        find_left = "gsF", -- Find surrounding (to the left)
        highlight = "gsh", -- Highlight surrounding
        replace = "gsr", -- Replace surrounding
        update_n_lines = "gsn", -- Update `n_lines`
      },
    },
  },
})
