---@module "lazy"
---@type LazySpec
return {
  {
    "stevearc/conform.nvim",
    lazy = true,
    event = { "BufWritePre" },
    cmd = { "ConformInfo" },
    ---@module "conform"
    ---@type conform.setupOpts
    opts = {
      formatters_by_ft = {
        lua = { "stylua" },
        toml = { "taplo" },
        javascript = { "biome", "prettierd", "prettier", stop_after_first = true },
        javascriptreact = { "biome", "prettierd", "prettier", stop_after_first = true },
        typescript = { "biome", "prettierd", "prettier", stop_after_first = true },
        typescriptreact = { "biome", "prettierd", "prettier", stop_after_first = true },
        json = { "biome", "prettierd", "prettier", stop_after_first = true },
        jsonc = { "biome", "prettierd", "prettier", stop_after_first = true },
        css = { { "prettierd", "prettier", stop_after_first = true } },
        scss = { { "prettierd", "prettier", stop_after_first = true } },
        html = { "prettierd", "prettier", stop_after_first = true },
        yaml = { "prettierd", "prettier", stop_after_first = true },
        markdown = { "prettierd", "prettier", stop_after_first = true },
        graphql = { "prettierd", "prettier", stop_after_first = true },
        c = { "clang-format" },
        cpp = { "clang-format" },
        cs = { "csharpier", "dotnet_format", stop_after_first = true },
        cmake = { "cmake_format" },
        gdscript = { "gdformat" },
        sh = { "shfmt" },
        bash = { "shfmt" },
        zsh = { "shfmt" },
        python = function(bufnr)
          if Prequire("conform").get_formatter_info("ruff_format", bufnr).available then
            return { "ruff_format" }
          else
            return { "isort", "black" }
          end
        end,
        tex = { "tex-fmt" },
      },
      formatters = {
        prettier = {
          args = { "--stdin-filepath", "$FILENAME", "--tab-width", "2", "--use-tabs", "false" },
        },
        shfmt = {
          prepend_args = { "-i", "2" },
        },
        prettier_markdown = function()
          local prettier_base = Prequire("conform.formatters.prettier")
          local tw = vim.api.nvim_get_option_value("textwidth", { buf = 0 })

          if tw > 0 then
            return vim.tbl_deep_extend("force", prettier_base, {
              args = { "--stdin-filepath", "$FILENAME", "--prose-wrap", "always", "--print-width", tostring(tw) },
            })
          else
            return prettier_base
          end
        end,
        csharpier = {
          args = { "--write-stdout" },
          stdin = true,
        },
        dotnet_format = {
          command = "dotnet format",
          args = { "--include", "$FILENAME", "--verbosity", "quiet" },
        },
      },
      format_on_save = function(bufnr)
        local ignore_filetypes = { "sql", "java" }
        if vim.tbl_contains(ignore_filetypes, vim.bo[bufnr].filetype) then
          return
        end
        if vim.g.disable_autoformat or vim.b[bufnr].disable_autoformat then
          return
        end
        local bufname = vim.api.nvim_buf_get_name(bufnr)
        if bufname:match("/node_modules/") then
          return
        end
        return { timeout_ms = 500, lsp_format = "fallback" }
      end,
    },
  },
}
