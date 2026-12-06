---@alias buf_handler function nvim_win_get_buf({window})

local cmd, keymap, api = vim.cmd, vim.keymap, vim.api
local modes = require("lib.modes")
local abbrev_modes = { modes.insert, modes.command_line }

local map_options = {
  noremap = true,
  silent = true,
  expr = false,
}

--- resolve_map_options: get keymap options, merge with custom options
---@param custom_options table<string, any>|nil Custom options to merge
---@return table<string, any> Merged keymap options
local function resolve_map_options(custom_options)
  if custom_options then
    map_options = require("utils.core").merge(map_options, custom_options)
  end
  return map_options
end

local M = {}

--- try: safely call a function, notify on error
---@param fn function Function to call
---@param ... any Arguments to pass to fn
---@return any|nil result Return value of fn, or nil on error
function M.try(fn, ...)
  local ok, res = pcall(fn, ...)
  if not ok then
    vim.notify(res, vim.log.levels.ERROR)
    return
  end
  return res
end

--- prequire: safely require a module, notify on error
---@param ... string Module name/path
---@return any|nil result The required module, or nil on error
function M.prequire(...)
  return M.try(require, ...)
end

--- apply_options: apply a table of options to a given scope
---@param scope table Target scope (e.g. vim.opt, vim.g)
---@param options table<string, any> Options to apply
function M.apply_options(scope, options)
  if not options then
    return nil
  end
  for opt, val in pairs(options) do
    scope[opt] = val
  end
end

--- map: create a new keymap
---@param mode string|table Mode(s) for the keymap (e.g. "n", "v", { "n", "v" })
---@param lhs string Left-hand side of the mapping
---@param rhs string|function Right-hand side of the mapping (command name)
---@param opts table<string, any>|nil Optional keymap options
function M.map(mode, lhs, rhs, opts)
  keymap.set(mode, lhs, rhs, resolve_map_options(opts))
end

-- loop through vim modes to create specialised map function
for _, mode in pairs(modes) do
  M[mode .. "map"] = function(...)
    ---@diagnostic disable-next-line: missing-parameter
    M.map(mode, ...)
  end
end

--- cmd_string: format string as vim command
---@param command string Command to format
---@return string cmd Formatted command string '<Cmd>{command}<CR>'
function M.cmd_string(command)
  return string.format("<Cmd>%s<CR>", command)
end

--- cmd_map: create a keymap to a vim function
---@param mode string|table Mode(s) for the keymap (e.g. "n", { "n", "v" }) or "n"
---@param lhs string Left-hand side of the mapping
---@param rhs string Right-hand side of the mapping (command name)
---@param opts table<string, any>|nil Optional keymap options
function M.cmd_map(mode, lhs, rhs, opts)
  mode = mode or { "n" }
  M.map(mode, lhs, M.cmd_string(rhs), resolve_map_options(opts))
end

-- loop through vim modes to create specialised cmd_map function
for _, mode in pairs(modes) do
  M["cmd_" .. mode .. "map"] = function(...)
    ---@diagnostic disable-next-line: missing-parameter
    M.cmd_map(mode, ...)
  end
end

--- unmap: remove an existing keymap
---@param mode string|table
---@param lhs string
---@param bufnr number|boolean
function M.unmap(mode, lhs, bufnr)
  local opts = {}
  if bufnr then
    opts["buffer"] = bufnr
  end
  keymap.del(mode, lhs, opts)
end

--- buf_map: create a new keymap at the buffer level
---@param mode string|table
---@param lhs string
---@param rhs string|function
---@param opts table
function M.buf_map(mode, lhs, rhs, opts)
  api.nvim_buf_set_keymap(api.nvim_get_current_buf(), mode, lhs, rhs, resolve_map_options(opts))
end

--- create_augroup: create autocommand augroup
---@param name string
function M.create_augroup(name)
  api.nvim_create_augroup(name, { clear = true })
end

--- create_autocmds: creates autocommands from a table
---@param dict table
function M.create_autocmds(dict)
  for event, opt_tbls in pairs(dict) do
    for _, opt_tbl in pairs(opt_tbls) do
      api.nvim_create_autocmd(event, opt_tbl)
    end
  end
end

--- command: create a user command
---@param name string
---@param fn function
---@param opts table
function M.command(name, fn, opts)
  api.nvim_create_user_command(name, fn, opts or {})
end

--- buf_command: create a user command at the buffer level
---@param bufnr buf_handler|number
---@param name string
---@param fn function
---@param opts table
function M.buf_create_command(bufnr, name, fn, opts)
  api.nvim_buf_create_user_command(bufnr, name, fn, opts or {})
end

--- create_abbrev: set vim abbreviations
---@param mode string
---@param abbrev string
---@param expansion string
function M.create_abbrev(mode, abbrev, expansion)
  cmd(string.format("%sabbrev %s %s", mode, abbrev, expansion))
end

-- loop through vim abbrev modes to create specialised abbrev function
for _, mode in pairs(abbrev_modes) do
  M["create_" .. mode .. "abbrev"] = function(...)
    ---@diagnostic disable-next-line: missing-parameter
    M.create_abbrev(mode, ...)
  end
end

--- create_abbrevs: set abbreviations from a table for specific modes
---@param mode string
---@param dict table
function M.create_abbrevs(mode, dict)
  for abbrevs, expansions in pairs(dict) do
    M.create_abbrev(mode, abbrevs, expansions)
  end
end

-- loop through vim abbrev modes to create specialised abbrev function
for _, mode in pairs(abbrev_modes) do
  M["create_" .. mode .. "abbrevs"] = function(...)
    ---@diagnostic disable-next-line: missing-parameter
    M.create_abbrevs(mode, ...)
  end
end

--- colorscheme: set colorscheme
---@param theme string Colorscheme name
function M.colorscheme(theme)
  api.nvim_cmd({
    cmd = "colorscheme",
    args = { theme },
  }, {})
end

return M
