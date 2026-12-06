---@diagnostic disable: need-check-nil

-------------------------------------------------------------------------------
------ VARIABLES
-------------------------------------------------------------------------------

local utils = Prequire("utils")
local apply_options = utils.apply_options
local colorscheme = utils.colorscheme

local opt, global = vim.opt, vim.g

-------------------------------------------------------------------------------
------ COLORSCHEME
-------------------------------------------------------------------------------

local palette = "soft"
local enabled = 1

apply_options(opt, {
  termguicolors = true,
  background = "dark",
})

apply_options(global, {
  gruvbox_material_background = palette,
  gruvbox_material_enable_italic = enabled,
  gruvbox_material_enable_bold = enabled,
  gruvbox_material_cursor = "auto",
  gruvbox_material_diagnostic_text_highlight = enabled,
})

colorscheme("gruvbox-material")

-------------------------------------------------------------------------------
------ HIGHLIGHTS
-------------------------------------------------------------------------------

local highlights = vim.api.nvim_set_hl

highlights(0, "Normal", { bg = "none" })
highlights(0, "WinSeparator", { bg = "none" })
highlights(0, "WhichKeyFloat", { bg = "#48423E" })
