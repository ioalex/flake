---@diagnostic disable: need-check-nil

---@module "lazy"
---@type LazySpec
return {
  {
    "nvim-treesitter/nvim-treesitter",
    lazy = false,
    build = ":TSUpdate",
    branch = "main",
    opts = {
      install_dir = Paths.ts_parsers,
      highlight = { enable = true },
      indent = { enable = true },
    },
    init = function()
      local treesitter_utils = Prequire("utils.plugins.treesitter")

      vim.api.nvim_create_autocmd("FileType", {
        callback = function()
          treesitter_utils.prompt_ts_parser_install()
          pcall(vim.treesitter.start)
          Prequire("nvim-treesitter").indentexpr()
        end,
      })
      treesitter_utils.ensure_ts_parser_installed()
    end,
    dependencies = {
      {
        "nvim-treesitter/nvim-treesitter-textobjects",
        branch = "main",
      },
      {
        "JoosepAlviste/nvim-ts-context-commentstring",
        main = "ts_context_commentstring",
        opts = { enable_autocmd = false },
      },
      {
        "HiPhish/rainbow-delimiters.nvim",
        main = "rainbow-delimiters.setup",
        opts = {
          query = {
            [""] = "rainbow-delimiters",
            lua = "rainbow-blocks",
            latex = "rainbow-blocks",
          },
          -- highlight = Config.highlights,
        },
      },
      {
        "windwp/nvim-ts-autotag",
        ft = {
          "html",
          "javascript",
          "typescript",
          "javascriptreact",
          "typescriptreact",
          "svelte",
          "vue",
          "tsx",
          "jsx",
          "xml",
          "php",
          "liquid",
          "markdown",
          "astro",
        },
      },
      {
        "RRethy/nvim-treesitter-endwise",
        ft = { "ruby", "lua", "vimscript", "bash" },
      },
      {
        "m-demare/hlargs.nvim",
        opts = {
          hl_priority = 10000,
        },
      },
      {
        "nvim-treesitter/nvim-treesitter-context",
        event = "BufEnter",
        main = "treesitter-context",
        opts = {
          max_lines = 5,
        },
      },
    },
  },
}
