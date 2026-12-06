local M = {}

-- greeter: greets the user
function M.greeter()
  local message = "welcome back, " .. os.getenv("USER")
  Prequire("utils.core").notify(message, vim.log.levels.INFO)
end

-- strip_trailing_whitespaces: strip trailing whitespaces in file
function M.strip_trailing_whitespaces()
  local cursor = vim.api.nvim_win_get_cursor(0)
  vim.api.nvim_command("%s/\\s\\+$//e")
  vim.api.nvim_win_set_cursor(0, cursor)
end

-- toggle_zero: toggle between 0 or ^
function M.toggle_zero()
  local normal = Prequire("lib.modes").normal
  local column = vim.api.nvim_win_get_cursor(0)[2]
  if column == 0 then
    vim.api.nvim_feedkeys("^", normal, "v:true")
  else
    vim.api.nvim_feedkeys("0", normal, "v:true")
  end
end

--- toggle_rel_number: toggle relative numbers
function M.toggle_rel_number()
  local rel_num = vim.wo.relativenumber

  if rel_num then
    vim.wo.relativenumber = false
  else
    vim.wo.relativenumber = true
  end
  vim.wo.number = true
end

--- toggle_line_wrap: toggle line wrap for buffer
function M.toggle_line_wrap()
  vim.opt.wrap = not (vim.opt.wrap:get())
end

--- toggle_bool: toggle boolean word - true/false
function M.toggle_bool()
  local get_word = vim.fn.expand("<cword>")
  local ciw = function(word)
    vim.cmd([[norm ciw]] .. word)
  end
  local dict = {
    ["true"] = "false",
    ["True"] = "False",
    ["false"] = "true",
    ["False"] = "True",
  }

  for key, value in pairs(dict) do
    if get_word == key then
      ciw(value)
    else
      print("Word under cursor needs to be '[Tt]rue' or '[Ff]alse'.")
    end
  end
end

-- open_uri_under_cursor: open the uri/url at current cursor position
-- Source: <https://www.reddit.com/r/neovim/comments/um3epn/what_are_your_prizedfavorite_lua_functions/i8140hi/>
function M.open_uri_under_cursor()
  local function open_uri(uri)
    if type(uri) ~= "nil" then
      uri = string.gsub(uri, "#", "\\#") --double escapes any # signs
      uri = '"' .. uri .. '"'
      vim.cmd("!xdg-open " .. uri .. " > /dev/null")
      vim.cmd("mode")
      -- print(uri)
      return true
    else
      return false
    end
  end
  local word_under_cursor = vim.fn.expand("<cWORD>")
  -- any uri with a protocol segment
  local regex_protocol_uri = "%a*:%/%/[%a%d%#%[%]%-%%+:;!$@/?&=_.,~*()]*"
  if open_uri(string.match(word_under_cursor, regex_protocol_uri)) then
    return
  end
  -- consider anything that looks like string/string a github link
  local regex_plugin_url = "[%a%d%-%.%_]*%/[%a%d%-%.%_]*"
  if open_uri("https://github.com/" .. string.match(word_under_cursor, regex_plugin_url)) then
    return
  end
end

-- source_dotenv: sources a dotenv file using vim-dotenv if the file exists
function M.source_dotenv()
  local file_path = Paths.cwd .. "/.env"
  if Prequire("utils.core").file_exists(file_path) then
    vim.cmd(":Dotenv .env")
    vim.notify("sourced dotenv.")
  else
    vim.notify("no dotenv file found.")
  end
end

return M
