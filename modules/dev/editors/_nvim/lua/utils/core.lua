local M = {}

-- merge: wrapper function around vim.tbl_deep_extend
function M.merge(...)
  return vim.tbl_deep_extend("force", ...)
end

function M.notify(content, type, opts, force)
  if force then
    if Prequire("lazy.core.config").plugins["nvim-notify"]._.loaded then
      pcall(require, "notify", content, type, opts)
    end
    return
  end

  vim.notify(content, type, opts)
end

-- file_exists: checks whether a file exists
-- @param name specify file name
function M.file_exists(name)
  local f = io.open(name, "r")
  if f ~= nil then
    io.close(f)
    return true
  else
    return false
  end
end

-- source_viml: sources a vimscript file if it exists
-- @param name specify file name
function M.source_viml(name)
  local viml_dir = Paths.config .. "/viml/"
  local file_path = viml_dir .. name .. ".vim"
  if M.file_exists(file_path) then
    vim.cmd("source " .. file_path)
  end
end

-- get_homedir: get home dir ($HOME)
function M.get_homedir()
  return os.getenv("HOME")
end

-- get_cwd: get current working dir ($PWD)
function M.get_cwd()
  return os.getenv("PWD")
end

-- setup_temp_dir: function to create and return directories in neovim cache
-- @param dir specify directory name
function M.setup_temp_dir(dir)
  local path = vim.fs.joinpath(Paths.cache, dir)
  os.execute("mkdir -p " .. path)
  return path
end

-- os_capture: function to retrieve console output
-- @param cmd specify console command
-- @param raw true/false read raw output
function M.os_capture(cmd, raw)
  local f = assert(io.popen(cmd, "r"))
  local s = assert(f:read("*a"))
  f:close()
  if raw then
    return s
  end
  s = string.gsub(s, "^%s+", "")
  s = string.gsub(s, "%s+$", "")
  s = string.gsub(s, "[\n\r]+", " ")
  return s
end

-- get_char_input: returns a single input char
function M.get_char_input()
  return vim.fn.nr2char(vim.fn.getchar())
end

-- clear_prompt: clears the command prompt
function M.clear_prompt()
  vim.api.nvim_command("normal :")
end

return M
