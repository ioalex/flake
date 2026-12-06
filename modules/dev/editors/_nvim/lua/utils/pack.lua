---@diagnostic disable: discard-returns
---@diagnostic disable: return-type-mismatch

local fn = vim.fn
local install_path = Paths.data .. "/lazy/lazy.nvim"

--- has_lazy: checks if lazy.nvim is already installed
---@return boolean # 'true' if lazy.nvim is installed
local function has_lazy()
  return fn.empty(fn.glob(install_path)) == 0
end

--- install_lazy: git clone lazy.nvim to install_path
local function install_lazy()
  fn.system({
    "git",
    "clone",
    "--filter=blob:none",
    "https://github.com/folke/lazy.nvim.git",
    "--branch=stable", -- latest stable release
    install_path,
  })
end

local M = {}

--- bootstrap: ensure lazy.nvim is installed and added to runtime
function M.bootstrap()
  if not has_lazy() then
    install_lazy()
  end
  vim.opt.rtp:prepend(install_path)
end

--- get_config: load plugin configuration from submodule path
---@param path string module path (e.g. "plugins.lsp")
---@return fun() # calls `require(path)`
function M.get_config(path)
  return function()
    string.format(require([[%s]]), path)
  end
end

return M
