---@diagnostic disable: need-check-nil

-- local notes = vim.fn.expand("$NOTES")
-- local zk = notes .. "/zk"
-- local jrnl = zk .. "/jrnl"

---@module "lazy"
---@type LazySpec
return {
  -- {
  --   "nvim-neorg/neorg",
  --   version = "*",
  --   ft = "norg",
  --   cmd = "Neorg",
  --   -- dependencies = { "luarocks.nvim" },
  --   opts = {
  --     load = {
  --       ["core.defaults"] = {},
  --       ["core.concealer"] = {
  --         config = {
  --           icons = {
  --             todo = {
  --               done = {
  --                 icon = "×",
  --               },
  --               undone = {
  --                 icon = " ",
  --               },
  --             },
  --           },
  --         },
  --       },
  --       ["core.export"] = {},
  --       ["core.export.markdown"] = {
  --         config = {
  --           extensions = { "metadata" },
  --         },
  --       },
  --       ["core.dirman"] = {
  --         config = {
  --           workspaces = {
  --             notes = notes,
  --             jrnl = jrnl,
  --             wiki = notes .. "/wiki",
  --             zet = notes .. "/zk",
  --           },
  --         },
  --       },
  --       ["core.completion"] = { config = { engine = "nvim-cmp", name = "[Norg]" } },
  --       ["core.integrations.nvim-cmp"] = {},
  --       ["core.integrations.treesitter"] = {},
  --     },
  --   },
  -- },
  {
    "nvim-orgmode/orgmode",
    event = "VeryLazy",
    ft = { "org" },
    config = function()
      require("orgmode").setup({
        org_agenda_files = "~/orgfiles/**/*",
        org_default_notes_file = "~/orgfiles/refile.org",
      })

      vim.lsp.enable("org")
    end,
  },
  {
    "seflue/org-link.nvim",
    event = "VeryLazy",
    opts = {},
  },
  {
    "akinsho/org-bullets.nvim",
    opts = {},
  },
  {
    "lukas-reineke/headlines.nvim",
    dependencies = "nvim-treesitter/nvim-treesitter",
    opts = {},
  },
  {
    "NFrid/due.nvim",
    ft = { "org", "norg" },
    opts = {},
  },
}
