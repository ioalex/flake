---@diagnostic disable: need-check-nil

local stdpath = vim.fn.stdpath
local core_utils = Prequire("utils.core")
local config = stdpath("config")
local data = stdpath("data")
local cache = stdpath("cache")
local state = stdpath("state")

return {
  config = config,
  data = data,
  cache = cache,
  state = state,
  spell = config .. "/spell/",
  lsp = config .. "/lsp/",
  snippets = config .. "/snippets/",
  sessions = data .. "/sessions/",
  mason_path = data .. "/mason/bin/",
  ts_parsers = data .. "/site/",
  home = core_utils.get_homedir(),
  cwd = core_utils.get_cwd(),
}
