M = {}

--- toggle_diagnostics: toggle lsp diagnostic
function M.toggle_diagnostics()
  local diagnostics_active = true
  diagnostics_active = not diagnostics_active
  if diagnostics_active then
    vim.diagnostic.show()
  else
    vim.diagnostic.hide()
  end
end

--- get_kind: return lsp completion item kind symbol
---@param kind string completion kind name
---@return string? # kind symbol string
function M.get_kind(kind)
  local kinds = vim.lsp.protocol.CompletionItemKind
  return kinds[kinds[kind]]:match("^.*%s")
end

return M
