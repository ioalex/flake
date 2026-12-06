-- Leader must be set before Lazy is called
vim.g.mapleader = " "
vim.g.maplocalleader = " "

Prequire("utils.pack").bootstrap()

Prequire("lazy").setup({
  spec = {
    { import = "plugins" },
    { import = "plugins.editor" },
    { import = "plugins.lang" },
    { import = "plugins.lsp" },
    { import = "plugins.vcs" },
  },
  install = {
    missing = false,
    colorscheme = { "gruvbox-material" },
  },
  ui = { border = "rounded" },
})
