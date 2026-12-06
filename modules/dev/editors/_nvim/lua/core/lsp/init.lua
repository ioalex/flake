---@diagnostic disable: need-check-nil

local lsp, diagnostic = vim.lsp, vim.diagnostic
local symbols = Prequire("lib.symbols")
local handlers = Prequire("core.lsp.handlers")

lsp.config("*", {
  on_attach = function(client, bufnr)
    handlers.on_attach(client, bufnr)
    if client.supports_method("textDocument/inlayHint") then
      lsp.inlay_hint.enable(true, { bufnr = bufnr })
    end
  end,
})

local lsp_files = vim.fn.glob(Paths.lsp .. "*.lua", true, true)
local servers = vim.tbl_map(function(f)
  return vim.fn.fnamemodify(f, ":t:r")
end, lsp_files)
-- vim.notify("LSP: enabling servers: " .. vim.inspect(servers), vim.log.levels.DEBUG)
lsp.enable(servers)

diagnostic.config({
  virtual_text = {
    spacing = 4,
    prefix = symbols.ui.SmallCircle,
    severity = { min = diagnostic.severity.WARN },
    format = function(diag)
      local message = diag.message:match("[^\n]*")
      return message
    end,
  },
  virtual_lines = false,
  signs = {
    text = {
      [diagnostic.severity.ERROR] = symbols.diagnostics.Error,
      [diagnostic.severity.WARN] = symbols.diagnostics.Warning,
      [diagnostic.severity.HINT] = symbols.diagnostics.Hint,
      [diagnostic.severity.INFO] = symbols.diagnostics.Information,
    },
    numhl = {
      [diagnostic.severity.ERROR] = "DiagnosticSignError",
      [diagnostic.severity.WARN] = "DiagnosticSignWarn",
    },
  },
  underline = { severity = { min = vim.diagnostic.severity.WARN } },
  update_in_insert = false,
  severity_sort = true,
  float = {
    border = "rounded",
    source = true,
    focusable = false,
    style = "minimal",
  },
})
