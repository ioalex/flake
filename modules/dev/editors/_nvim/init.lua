if not vim.g.vscode then
  vim.tbl_map(require, { "globals", "config", "core" })
end
