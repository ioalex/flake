---@diagnostic disable: need-check-nil
---@diagnostic disable: cast-local-type

local headers = Prequire("lib.headers")

M = {}

M.get_header = setmetatable(headers, {
  __index = function(t, key)
    if key == "random" then
      local keys = {}
      for k, _ in pairs(headers) do
        table.insert(keys, k)
      end
      return t[keys[math.random(#keys)]]
    else
      return t[key]
    end
  end,
})

function M.button(sc, icon, txt, keybind, keybind_opts)
  local dashboard = Prequire("alpha.themes.dashboard")
  local b = dashboard.button(sc, icon .. " > " .. txt, keybind, keybind_opts or {})
  b.opts.hl = "Function"
  b.opts.hl_shortcut = "Type"
  return b
end

function M.footer()
  local handle = io.popen("fortune wisdom")
  if handle == nil then
    handle = ""
  end
  local fortune = handle:read("*a")
  handle:close()
  return fortune
end

return M
