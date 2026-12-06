---@module "lazy"
---@type LazySpec
return {
  {
    "sainnhe/gruvbox-material",
    lazy = false,
    priority = 1000,
    config = function()
      Prequire("core.colors")
    end,
  },
}
