---@diagnostic disable: need-check-nil

local M = {}

function M.lsp_keymaps(client, bufnr)
  local map = Prequire("utils").map
  local mode = Prequire("lib.modes")

  local function nmap(lhs, rhs, desc)
    if desc then
      desc = "[LSP]: " .. desc
    end

    local bufopts = { buffer = bufnr, desc = desc }
    map(mode.normal, lhs, rhs, bufopts)
  end

  --[[ local function vmap(lhs, rhs, desc)
    if desc then
      desc = "[LSP]: " .. desc
    end

    local bufopts = { noremap = true, silent = true, buffer = bufnr, desc = desc }
    map(mode.visual_select, lhs, rhs, bufopts)
  end ]]

  nmap("gd", vim.lsp.buf.definition, "[G]oto [D]efinition")
  nmap("gt", vim.lsp.buf.type_definition, "Type [D]efinition")
  nmap("<leader>ca", vim.lsp.buf.code_action, "[C]ode [A]ction")
  nmap("<leader>rn", vim.lsp.buf.rename, "[R]e[n]ame")
  nmap("K", vim.lsp.buf.hover, "Hover Documentation")
  nmap("<C-k>", vim.lsp.buf.signature_help, "Signature Documentation")

  --[[ nmap("gh", "<cmd>Lspsaga finder<CR>", "[G]oto Defintion")
  nmap("gd", "<cmd>Lspsaga peek_definition<CR>", "Peek Defintion")
  nmap("gt", "<cmd>Lspsaga peek_type_definition<CR>", "Peek Type Definition")
  nmap("gra", "<cmd>Lspsaga code_action<CR>", "Code [A]ction")
  vmap("gra", "<cmd>Lspsaga code_action<CR>", "Code [A]ction")
  nmap("<leader>ca", "<cmd>Lspsaga code_action<CR>", "[C]ode [A]ction")
  vmap("<leader>ca", "<cmd>Lspsaga code_action<CR>", "[C]ode [A]ction")
  nmap("grn", "<cmd>Lspsaga rename<CR>", "[R]e[n]ame")
  nmap("<leader>rn", "<cmd>Lspsaga rename<CR>", "[R]e[n]ame")
  nmap("K", "<cmd>Lspsaga hover_doc<CR>", "Hover Documentation") ]]

  --[[ if client.supports_method("textDocument/implementation") then
    nmap("gI", vim.lsp.buf.implementation, "[G]oto [I]mplementation")
  end
  if client.supports_method("textDocument/declaration") then
    nmap("gD", vim.lsp.buf.declaration, "[G]oto [D]eclaration")
  end ]]
end

return M
