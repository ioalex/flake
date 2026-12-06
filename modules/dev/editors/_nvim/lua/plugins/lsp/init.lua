---@diagnostic disable: need-check-nil

local servers = Config.lsp_servers
-- local symbols = Prequire("lib.symbols")

---@module "lazy"
---@type LazySpec
return {
  {
    "mason-org/mason.nvim",
    build = ":MasonUpdate",
    event = "BufReadPre",
    ---@class MasonSettings
    opts = {
      registries = {
        "github:mason-org/mason-registry",
        "github:Crashdummyy/mason-registry",
      },
    },
  },
  {
    "mason-org/mason-lspconfig.nvim",
    event = { "BufReadPre", "BufNewFile" },
    dependencies = { "neovim/nvim-lspconfig" },
    opts = { ensure_installed = servers },
  },
  {
    "j-hui/fidget.nvim",
    opts = {},
  },
  --[[ {
    "nvimdev/lspsaga.nvim",
    event = "LspAttach",
    dependencies = {
      "nvim-tree/nvim-web-devicons",
      "nvim-treesitter/nvim-treesitter",
    },
    opts = {
      symbol_in_winbar = {
        enable = false,
      },
      ui = {
        code_action = symbols.ui.Lightbulb,
      },
    },
  }, ]]
  {
    "ray-x/lsp_signature.nvim",
    event = "InsertEnter",
    opts = {
      bind = true,
      always_trigger = true,
      hint_prefix = "<>",
      auto_close_after = 20,
      handler_opts = {
        border = "rounded",
      },
    },
  },
  {
    "RRethy/vim-illuminate",
    name = "illuminate",
    event = "VeryLazy",
    config = function()
      Prequire("illuminate").configure({
        delay = 200,
        large_file_cutoff = 2000,
        large_file_overrides = {
          providers = { "lsp" },
        },
        --[[ providers = {
          "lsp",
        }, ]]
      })
    end,
  },
}
