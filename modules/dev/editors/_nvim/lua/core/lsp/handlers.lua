---@diagnostic disable: need-check-nil, inject-field

local api, lsp, diagnostic = vim.api, vim.lsp, vim.diagnostic
-- local navic = Prequire("nvim-navic")

local M = {}

local function lsp_autocmds(client, bufnr)
  if client.server_capabilities.documentHighlightProvider then
    local lsp_highlights = api.nvim_create_augroup("LspHighlights", { clear = false })
    api.nvim_create_autocmd("CursorHold", {
      group = lsp_highlights,
      buffer = bufnr,
      desc = "[LSP]: Resolve document highlights for the current buffer on CursorHold event.",
      callback = lsp.buf.document_highlight,
    })

    api.nvim_create_autocmd("CursorMoved", {
      group = lsp_highlights,
      buffer = bufnr,
      desc = "[LSP]: Removes document highlights from current buffer on CursorMoved event.",
      callback = lsp.buf.clear_references,
    })
  end

  local lsp_diagnostics = api.nvim_create_augroup("LspDiagnostics", { clear = false })

  api.nvim_create_autocmd("CursorHold", {
    group = lsp_diagnostics,
    buffer = bufnr,
    desc = "[LSP]: Show diagnostics in a floating window on CursorHold event.",
    callback = function()
      diagnostic.open_float({ focusable = false })
    end,
  })

  api.nvim_create_autocmd("ModeChanged", {
    group = lsp_diagnostics,
    pattern = { "n:i", "v:s" },
    desc = "[LSP]: Disable diagnostics while typing.",
    callback = function()
      diagnostic.enable(false)
    end,
  })

  api.nvim_create_autocmd("ModeChanged", {
    group = lsp_diagnostics,
    pattern = "i:n",
    desc = "[LSP]: Enable diagnostics when leaving insert mode.",
    callback = function()
      diagnostic.enable(true)
    end,
  })
end

function M.on_attach(client, bufnr)
  Prequire("core.keymaps.lsp").lsp_keymaps(client, bufnr)
  lsp_autocmds(client, bufnr)
  --[[ if client.server_capabilities.documentSymbolProvider then
    navic.attach(client, bufnr)
  end ]]
end

return M
