---@diagnostic disable: need-check-nil

local setup_temp_dir = Prequire("utils.core").setup_temp_dir

local venv = Paths.data .. "/venv/bin/python"
local pnpm = Paths.data .. "/node/node_modules/neovim/bin/cli.js"

local M = {}

-------------------------------------------------------------------------------
------ PROVIDERS
-------------------------------------------------------------------------------

M.providers = {
  python3 = venv,
  node = pnpm,
}

-------------------------------------------------------------------------------
------ TEMP FILES
-------------------------------------------------------------------------------

M.temp_dir = true
M.temp_files = {
  swap_dir = setup_temp_dir("swap"),
  backup_dir = setup_temp_dir("backup"),
  undo_dir = setup_temp_dir("undo"),
}

-------------------------------------------------------------------------------
------ SPELL
-------------------------------------------------------------------------------

M.spellfile = Paths.spell .. "en.utf-8.add"

-------------------------------------------------------------------------------
------ UI
-------------------------------------------------------------------------------

M.fillchars = {
  foldopen = "",
  foldclose = "",
  fold = " ",
  foldsep = " ",
  diff = "╱",
  eob = " ",
}

M.highlights = {
  "RainbowYellow",
  "RainbowBlue",
  "RainbowOrange",
  "RainbowGreen",
  "RainbowViolet",
  "RainbowCyan",
}

-------------------------------------------------------------------------------
------ TREESITTER
-------------------------------------------------------------------------------

M.ts_parsers_ensure_install = {
  -- web
  "html",
  "css",
  "scss",
  "javascript",
  "typescript",
  "tsx",
  "astro",
  "vue",
  "razor",
  "php",
  -- data & config
  "json",
  "json5",
  "yaml",
  "toml",
  "xml",
  -- scripting
  "python",
  "ruby",
  "bash",
  "lua",
  "luadoc",
  -- systems
  "c_sharp",
  "cpp",
  "gdscript",
  -- markup & docs
  "markdown",
  "markdown_inline",
  "latex",
  "bibtex",
  -- query & data
  "sql",
  "graphql",
  "http",
  -- tooling
  "dockerfile",
  "make",
  "ssh_config",
  -- styling
  "styled",
  "rasi",
  -- git
  "gitcommit",
  "gitattributes",
  "git_config",
  "git_rebase",
  "diff",
  -- vim
  "vim",
  "vimdoc",
  "query",
  -- misc
  "jsdoc",
  "comment",
  "regex",
  "ledger",
  "todotxt",
}

-------------------------------------------------------------------------------
------ LSP
-------------------------------------------------------------------------------

M.lsp_servers = {
  "bashls",
  "clangd",
  "cssls",
  "cssmodules_ls",
  "emmet_ls",
  "html",
  "jsonls",
  "lemminx",
  "marksman",
  "sqlls",
  "stylelint_lsp",
  "ts_ls",
  "tailwindcss",
  "lua_ls",
  "vimls",
  "yamlls",
  "nil_ls",
}

return M
