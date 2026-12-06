local mason_path = Paths.mason_path

local runtime_path = vim.split(package.path, ";")
table.insert(runtime_path, "lua/?.lua")
table.insert(runtime_path, "lua/?/init.lua")

---@type vim.lsp.Config
return {
  cmd = vim.fn.exepath("lua-language-server") and { vim.fn.exepath("lua-language-server") }
    or { mason_path .. "lua-language-server" },
  filetypes = { "lua" },
  root_markers = {
    ".luarc.json",
    ".luarc.jsonc",
    ".luacheckrc",
    ".stylua.toml",
    "stylua.toml",
    "selene.toml",
    "selene.yml",
    "init.lua",
    ".git",
  },
  settings = {
    hint = { enable = true },
    Lua = {
      runtime = {
        version = "LuaJIT",
        path = runtime_path,
      },
      diagnostics = {
        globals = { "vim" },
        disable = { "missing-fields" },
      },
      format = { enable = false },
      workspace = {
        library = {
          library = {
            vim.env.VIMRUNTIME,
            Paths.config .. "/lua",
          },
        },
        telemetry = {
          enable = false,
        },
      },
    },
  },
}
