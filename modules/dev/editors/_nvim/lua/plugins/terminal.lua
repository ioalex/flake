---@module "lazy"
---@type LazySpec
return {
  {
    "akinsho/toggleterm.nvim",
    version = "*",
    keys = "<C-\\>",
    opts = {
      size = function(term)
        if term.direction == "horizontal" then
          return 16
        elseif term.direction == "vertical" then
          return vim.o.columns * 0.38
        end
      end,
      open_mapping = [[<c-\>]],
      direction = "horizontal",
      float_ops = {
        border = "single",
      },
    },
  },
}
