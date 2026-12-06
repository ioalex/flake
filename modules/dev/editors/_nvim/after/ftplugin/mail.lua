local opt = vim.opt_local

opt.spell = true
opt.spelllang = "en_us"
opt.fo:append("aw")

Prequire("utils").nmap("<Leader>x", "ZZ")
