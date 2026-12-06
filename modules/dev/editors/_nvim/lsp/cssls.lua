local opts = { validate = true, lint = { unknownAtRules = "ignore" } }

---@type vim.lsp.Config
return {
  filetypes = { "css", "scss", "less" },
  root_markers = { "package.json", ".git" },
  settings = {
    css = opts,
    scss = opts,
    less = opts,
  },
}
