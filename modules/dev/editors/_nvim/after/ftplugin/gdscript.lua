---@diagnostic disable: need-check-nil

local port = tonumber(os.getenv("GDScript_Port")) or 6005
local cmd = vim.lsp.rpc.connect("127.0.0.1", port)
local pipe = "$HOME/.cache/nvim/godot-server.pipe"

local function find_root_dir()
  return vim.fs.dirname(vim.fs.find({ "project.godot", ".git" }, { upward = true })[1])
end

vim.lsp.start({
  name = "Godot",
  cmd = cmd,
  root_dir = find_root_dir(),
  on_attach = function()
    vim.api.nvim_command(string.format("echo serverstart('%s')", pipe))
  end,
})

local opt = vim.opt_local
local indent = 4

opt.tabstop = indent
opt.softtabstop = indent
opt.shiftwidth = indent
opt.expandtab = false

--[[ local dap = Prequire("dap")

dap.adapters.godot = {
  type = "server",
  host = "127.0.0.1",
  port = 6006,
}

dap.configurations.gdscript = {
  {
    type = "godot",
    request = "launch",
    name = "Launch scene",
    project = "${workspaceFolder}",
    launch_scene = true,
  },
} ]]
