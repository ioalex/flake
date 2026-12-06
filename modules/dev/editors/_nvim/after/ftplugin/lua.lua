local opt = vim.opt_local

opt.expandtab = false
opt.commentstring = "--%s"

-- Navigate to configuration files with "gf".
opt.suffixesadd:prepend(".lua")
opt.suffixesadd:prepend("init.lua")
opt.path:prepend(Paths.config .. "/lua")
