---@diagnostic disable: need-check-nil

---@module "lazy"
---@type LazySpec
return {
  {
    "folke/flash.nvim",
    event = "VeryLazy",
    ---@type Flash.Config
    opts = {},
  -- stylua: ignore
  keys = {
    { "s", mode = { "n", "x", "o" }, function() Prequire("flash").jump() end, desc = "Flash" },
    { "S", mode = { "n", "x", "o" }, function()  Prequire("flash").treesitter() end, desc = "Flash Treesitter" },
    { "r", mode = "o", function() Prequire("flash").remote() end, desc = "Remote Flash" },
    { "R", mode = { "o", "x" }, function() Prequire("flash").treesitter_search() end, desc = "Treesitter Search" },
    { "<c-s>", mode = { "c" }, function() Prequire("flash").toggle() end, desc = "Toggle Flash Search" },
  },
  },
  {
    "hedyhli/outline.nvim",
    lazy = true,
    cmd = { "Outline", "OutlineOpen" },
    keys = {
      { "<leader>|", "<cmd>Outline<CR>", desc = "Toggle outline/aerial view" },
    },
    opts = {},
  },
}
