local M = {}

--- git_add: stage the current file and commit
function M.git_add()
  vim.cmd("G add %")
  vim.cmd("G commit --verbose")
end

--- get_remote: return the gitHub remote url
---@return string # github remote url
function M.get_remote()
  local remote = ""
  local result = io.popen("git config --get remote.origin.url"):read()
  if result then
    remote = result:gsub("https://github.com/", "gh:"):gsub(".git", "") or ""
  end
  return remote
end

vim.api.nvim_create_user_command("GitAdd", M.git_add, { nargs = 0 })

return M
