local M = {}

local treesitter = Prequire("nvim-treesitter")

-- prompt_ts_parser_install: prompts the user to install treesitter parses
--  if not already installed for current buffer
function M.prompt_ts_parser_install()
  local lang = vim.treesitter.language.get_lang(vim.bo.filetype)
  if not lang then
    return
  end

  local available_parsers = treesitter.get_available()
  if not vim.tbl_contains(available_parsers, lang) then
    return
  end

  local installed_parsers = treesitter.get_installed()
  if vim.tbl_contains(installed_parsers, lang) then
    return
  end

  vim.schedule(function()
    local res = vim.fn.input("Install treesitter parser for '" .. lang .. "'? (y/N): ")
    if res:match("^[yY]") then
      treesitter.install(lang):wait()
    end
  end)
end

function M.ensure_ts_parser_installed()
  local installed_parsers = treesitter.get_installed()
  local parsers_to_install = vim
    .iter(Config.ts_parsers_ensure_install)
    :filter(function(parser)
      return not vim.tbl_contains(installed_parsers, parser)
    end)
    :totable()
  treesitter.install(parsers_to_install)
end

return M
