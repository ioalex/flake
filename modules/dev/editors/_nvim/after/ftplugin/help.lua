vim.wo.list = false

vim.cmd("wincmd L")

local keymap_opts = { noremap = true, silent = true, nowait = true, buffer = true }

Prequire("utils").nmap("q", "<cmd>q!<CR>", keymap_opts)
Prequire("utils").nmap("<CR>", "<C-]>", keymap_opts)
