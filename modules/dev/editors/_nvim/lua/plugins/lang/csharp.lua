---@module "lazy"
---@type LazySpec
return {
  {
    "seblyng/roslyn.nvim",
    ---@module 'roslyn.config'
    ---@type RoslynNvimConfig
    event = "LspAttach",
    ft = { "cs", "razor" },
    dependencies = { "mason-org/mason.nvim", "j-hui/fidget.nvim" },
    opts = {},
  },
}
