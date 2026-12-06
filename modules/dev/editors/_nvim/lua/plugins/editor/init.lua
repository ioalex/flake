---@module "lazy"
---@type LazySpec
return {
  {
    "NMAC427/guess-indent.nvim",
    event = "VeryLazy",
    opts = {},
  },
  {
    "kylechui/nvim-surround",
    keys = { { "s", mode = "v" }, "<C-g>s", "<C-g>S", "ys", "yss", "yS", "cs", "ds" },
    opts = { move_cursor = true, keymaps = { visual = "s" } },
  },
  {
    "Vonr/align.nvim",
    branch = "v2",
    keys = {
      { "aa", mode = "x" },
      { "ad", mode = "x" },
      { "aw", mode = "x" },
      { "ar", mode = "x" },
      { "gaw", mode = "n" },
      { "gaa", mode = "n" },
    },
  },
  {
    "hrsh7th/nvim-pasta",
    keys = { { "p" or "P", mode = "x" }, "p", "P" },
  },
  {
    "johmsalas/text-case.nvim",
    keys = { "se", "so" },
    config = true,
  },
  {
    "tzachar/highlight-undo.nvim",
    keys = "u",
    opts = {
      duration = 300,
      undo = {
        hlgroup = "HighlightUndo",
        mode = "n",
        lhs = "u",
        map = "undo",
        opts = {},
      },
      redo = {
        hlgroup = "HighlightUndo",
        mode = "n",
        lhs = "<C-r>",
        map = "redo",
        opts = {},
      },
      highlight_for_count = true,
    },
  },
}
