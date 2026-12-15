-- Debugs the test at the cursor, or every test in the file when the cursor isn't in one.
-- The keys and debuggers are in plugin/dap.lua.
local M = {}

--- The debugger for compiled languages that comes with Apple's developer tools.
---@return dap.ExecutableAdapter
function M.lldb_adapter()
  local path = vim.trim(vim.system({ "xcrun", "-f", "lldb-dap" }, { text = true }):wait().stdout or "")
  return {
    type = "executable",
    command = path ~= "" and path or "lldb-dap",
    name = "lldb",
    options = { initialize_timeout_sec = 30 }, -- The first start takes a while
  }
end

---@param message string
local function fail(message)
  vim.notify(message, vim.log.levels.ERROR)
end

--- The syntax nodes around the cursor, innermost first.
---@return fun(): TSNode?
local function nodes_at_cursor()
  vim.treesitter.get_parser():parse()
  local node = vim.treesitter.get_node({ ignore_injections = true })
  return function()
    local current = node
    node = node and node:parent()
    return current
  end
end

-- Jest --

local jest_blocks = { describe = true, fdescribe = true, xdescribe = true, it = true, fit = true, test = true }

--- A pattern for Jest's `-t`, made of the names of the `describe` and `it` blocks around the cursor.
---@return string?
local function jest_name_pattern()
  local names = {}
  local in_test = false

  for node in nodes_at_cursor() do
    local called = node:type() == "call_expression" and node:field("function")[1]
    local title = called and node:field("arguments")[1]:named_child(0)
    local block = called and vim.treesitter.get_node_text(called, 0):match("^%a+")

    if title and jest_blocks[block] and (title:type() == "string" or title:type() == "template_string") then
      local text = vim.treesitter.get_node_text(title, 0):sub(2, -2):gsub("\\(['\"`])", "%1")
      local is_table = vim.treesitter.get_node_text(called, 0):find(".each", 1, true) ~= nil
      -- Values filled in when the test runs can be anything
      text = text:gsub("%${.-}", "\0")
      if is_table then
        text = text:gsub("%%[%a#]", "\0"):gsub("%$[%w_.#]+", "\0")
      end
      text = text:gsub("[%^%$%.%*%+%?%(%)%[%]{}|\\/]", "\\%0"):gsub("%z", ".*")

      table.insert(names, 1, text)
      in_test = in_test or not block:find("describe")
    end
  end

  if #names > 0 then
    return "^" .. table.concat(names, " ") .. (in_test and "$" or " ")
  end
end

local function debug_jest()
  local file = vim.api.nvim_buf_get_name(0)
  local jest = "node_modules/jest/bin/jest.js"
  local installed = vim.fs.root(file, function(_, path)
    return vim.uv.fs_stat(vim.fs.joinpath(path, jest)) ~= nil
  end)
  if not installed then
    return fail("Jest isn't installed in this project")
  end

  local args = { "--runInBand", "--coverage=false", "--testTimeout=3600000", "--runTestsByPath", file }
  local pattern = jest_name_pattern()
  if pattern then
    vim.list_extend(args, { "--testNamePattern", pattern })
  end

  require("dap").run({
    type = "pwa-node",
    request = "launch",
    name = "Jest: " .. (pattern or vim.fs.basename(file)),
    program = vim.fs.joinpath(installed, jest),
    args = args,
    cwd = vim.fs.root(
      file,
      { { "jest.config.js", "jest.config.ts", "jest.config.mjs", "jest.config.cjs" }, "package.json" }
    ),
    console = "integratedTerminal",
    sourceMaps = true,
    -- Step through the project's code only
    skipFiles = { "<node_internals>/**", "**/node_modules/**" },
  })
end

-- Zig --

---@return string?
local function zig_test_name()
  for node in nodes_at_cursor() do
    if node:type() == "test_declaration" then
      local name = node:named_child(0)
      if name and name:type() == "string" then
        return "test." .. vim.treesitter.get_node_text(name, 0):sub(2, -2)
      elseif name and name:type() == "identifier" then
        return "decltest." .. vim.treesitter.get_node_text(name, 0)
      end
    end
  end
end

--- The command `zig build test` uses for this file, so the project's own modules are found.
---@param output string
---@param file string Path from the project's root
---@return string[]?
local function zig_test_command(output, file)
  local first
  for line in output:gmatch("[^\n]+") do
    local command = line:match("(%S*zig test .+)$")
    if command then
      local args = vim.tbl_filter(function(arg)
        return not vim.startswith(arg, "--listen")
      end, vim.split(command, " ", { trimempty = true }))
      if vim.list_contains(args, "-Mroot=" .. file) then
        return args
      end
      first = first or args
    end
  end
  return first
end

local function debug_zig()
  local file = vim.api.nvim_buf_get_name(0)
  local name = zig_test_name()
  local root = vim.fs.root(file, "build.zig")
  local cwd = root or vim.fs.dirname(file)
  local binary = vim.fn.tempname()

  ---@param command string[]
  local function build_and_debug(command)
    vim.list_extend(command, { "--test-no-exec", "-femit-bin=" .. binary })
    if name then
      vim.list_extend(command, { "--test-filter", name })
    end
    vim.system(command, { cwd = cwd, text = true }, function(result)
      vim.schedule(function()
        if result.code ~= 0 then
          return fail(vim.trim(result.stderr))
        end
        require("dap").run({
          type = "lldb",
          request = "launch",
          name = "Zig: " .. (name or vim.fs.basename(file)),
          program = binary,
          cwd = cwd,
        })
      end)
    end)
  end

  vim.notify("Building the test...")
  if not root then
    return build_and_debug({ "zig", "test", file })
  end
  vim.system({ "zig", "build", "test", "--verbose" }, { cwd = root, text = true }, function(result)
    local command = zig_test_command(result.stderr, assert(vim.fs.relpath(root, file)))
    vim.schedule(function()
      build_and_debug(command or { "zig", "test", file })
    end)
  end)
end

local runners = {
  javascript = debug_jest,
  javascriptreact = debug_jest,
  typescript = debug_jest,
  typescriptreact = debug_jest,
  rust = function()
    vim.cmd.RustLsp("debug")
  end,
  zig = debug_zig,
}

function M.run()
  local runner = runners[vim.bo.filetype]
  if not runner then
    return fail("No test debugger for this kind of file")
  end
  vim.cmd("silent update") -- The debugger reads the saved file
  runner()
end

return M
