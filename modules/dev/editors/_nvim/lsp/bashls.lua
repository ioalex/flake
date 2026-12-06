local mason_path = Paths.mason_path

---@type vim.lsp.Config
return {
  cmd = { mason_path .. "bash-language-server", "start" },
  filetypes = { "bash", "sh", "zsh" },
  root_markers = { ".git", vim.uv.cwd() },
  settings = {
    bashIde = {
      globPattern = vim.env.GLOB_PATTERN or "*@(.sh|.inc|.bash|.command)",
      tabSize = 2,
      insertSpaces = true,
      enableSourceErrorDiagnostics = true,
      enableCodeLens = true,
      includeAllWorkspaceSymbols = true,
      backgroundAnalysisMaxFiles = 500,
      shellcheckPath = "shellcheck",
      shellcheckArguments = {
        "--shell=bash",
        "--format=json",
      },
    },
  },
}
