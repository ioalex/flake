local opt = vim.opt_local
opt.foldenable = true
opt.foldmethod = "syntax"
opt.swapfile = false
opt.undofile = false

local keymap_opts = { noremap = true, silent = true, nowait = true, buffer = true }

Prequire("utils").nmap("q", "<cmd>q!<CR>", keymap_opts)
Prequire("utils").nmap("=", "za", keymap_opts)
