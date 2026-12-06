---@module "lazy"
---@type LazySpec
return {
  { "b0o/schemastore.nvim", ft = { "json", "javascript" } },
  {
    "axelvc/template-string.nvim",
    ft = { "typescript", "javascript", "typescriptreact", "javascriptreact", "python", "cs" },
    opts = {},
  },
  { "zdharma-continuum/zinit-vim-syntax", ft = "zsh" },
  { "waycrate/swhkd-vim", ft = { "swhkd", "conf" } },
  {
    "isak102/ghostty.nvim",
    main = "ghostty",
    cond = function()
      local filename = vim.fn.expand("%:t")
      return filename:match("config") ~= nil
    end,
    opts = {},
  },
  {
    "QuickGD/quickgd.nvim",
    ft = { "gdshader", "gdshaderinc", "gdscript" },
    cmd = { "GodotRun", "GodotRunLast", "GodotStart" },
    init = function()
      vim.filetype.add({
        extension = {
          gdshaderinc = "gdshaderinc",
        },
      })
    end,
    config = true,
    opts = {
      telescope = false,
      treesitter = true,
      cmp = false,
    },
  },
}
