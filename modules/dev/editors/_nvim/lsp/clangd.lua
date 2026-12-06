local mason_path = Paths.mason_path

local InlayHints = {
  Enabled = true,
  Designators = true,
  DeducedTypes = true,
  ParameterNames = true,
}

---@type vim.lsp.Config
return {
  cmd = { mason_path .. "clangd" },
  filetypes = { "c", "cpp", "objc", "objcpp" },
  root_markers = {
    ".clangd",
    ".clang-tidy",
    ".clang-format",
    "compile_commands.json",
    "compile_flags.txt",
    ".git",
  },
  capabilities = {
    textDocument = {
      completion = {
        editsNearCursor = true,
      },
    },
    offsetEncoding = { "utf-8", "utf-16" },
  },
  settings = {
    clangd = {
      fallbackFlags = { "-std=c++20" },
      InlayHints = InlayHints,
    },
  },
}
