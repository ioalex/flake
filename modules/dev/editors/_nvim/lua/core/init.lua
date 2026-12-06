Prequire("vim._core.ui2").enable({})

local _deprecate = vim.deprecate
vim.deprecate = function(name, ...)
  if name == "client.supports_method" then
    return
  end
  _deprecate(name, ...)
end

local modules = {
  "options",
  -- "event",
  "pack",
  "keymaps",
  "lsp",
  "usrcmd",
  "abbrevs",
}

for i = 1, #modules, 1 do
  local path = "core."
  local ok, err = Prequire(path .. modules[i])
  if not ok then
    error("Error loading " .. modules[i] .. "\n\n" .. err)
  end
  local async
  async = vim.loop.new_async(vim.schedule_wrap(function()
    pcall(require, path .. modules[i])
    async:close()
  end))
  async:send()
end
