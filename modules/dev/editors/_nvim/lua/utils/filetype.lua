local create_autocmds = Prequire("utils").create_autocmds

local M = {}

--- setf: set the filetype of the current buffer if not already set
---@param filetype string filetype to assign (e.g. "lua", "markdown")
function M.setf(filetype)
  if vim.fn.did_filetype() == 0 then
    vim.opt_local.ft = filetype
  end
end

--- set_filetype: register autocmds to set filetype on BufNewFile and BufRead
---@param pattern string filename pattern to match (e.g. "*.mdx")
---@param target string filetype to assign when pattern matches (e.g. "markdown")
function M.set_filetype(pattern, target)
  local SetFiletype = vim.api.nvim_create_augroup("filetype", { clear = true })
  local set_filetype_dict = {
    BufNewFile = {
      {
        group = SetFiletype,
        pattern = pattern,
        desc = "Set filetype to " .. target .. ".",
        callback = function()
          M.setf(target)
        end,
      },
    },
    BufRead = {
      {
        group = SetFiletype,
        pattern = pattern,
        desc = "Set filetype to " .. target .. ".",
        callback = function()
          M.setf(target)
        end,
      },
    },
  }

  create_autocmds(set_filetype_dict)
end

return M
