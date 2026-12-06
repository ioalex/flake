---@diagnostic disable: need-check-nil

---@module "lazy"
---@type LazySpec
return {
  {
    "numToStr/Comment.nvim",
    lazy = false,
    opts = {
      ignore = "^$",
      pre_hook = function(ctx)
        return Prequire("ts_context_commentstring.integrations.comment_nvim").create_pre_hook()(ctx)
      end,
    },
  },
  {
    "danymat/neogen",
    cmd = "Neogen",
    dependencies = "nvim-treesitter/nvim-treesitter",
    opts = {
      snippet_engine = "luasnip",
      languages = {
        lua = {
          template = {
            annotation_convention = "emmylua",
          },
        },
      },
    },
  },
  {
    "folke/todo-comments.nvim",
    event = "VeryLazy",
    dependencies = "nvim-lua/plenary.nvim",
    opts = {},
  },
}
