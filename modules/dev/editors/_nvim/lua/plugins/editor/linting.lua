---@diagnostic disable: need-check-nil

---@module "lazy"
---@type LazySpec
return {
  {
    "mfussenegger/nvim-lint",
    event = {
      "BufReadPre",
      "BufNewFile",
    },
    config = function()
      local lint = Prequire("lint")
      local linters = lint.linters
      local lint_augroup = vim.api.nvim_create_augroup("lint", { clear = true })

      lint.linters_by_ft = {
        lua = { "luacheck" },
        javascript = { "eslint_d" },
        typescript = { "eslint_d" },
        javascriptreact = { "eslint_d" },
        typescriptreact = { "eslint_d" },
        json = { "jsonlint" },
        jsonc = { "jsonlint" },
        css = { "stylelint" },
        scss = { "stylelint" },
        markdown = { "markdownlint" },
        c = { "cppcheck" },
        cpp = { "cppcheck" },
        gdscript = { "gdlint" },
        sh = { "shellcheck" },
        bash = { "shellcheck" },
        zsh = { "shellcheck" },
        python = { "pylint" },
      }

      linters.eslint_d = {
        args = {
          "--no-warn-ignored",
          "--format",
          "json",
          "--stdin",
          "--stdin-filename",
          function()
            return vim.fn.expand("%:p")
          end,
        },
      }

      vim.api.nvim_create_autocmd({ "BufEnter", "BufWritePost", "InsertLeave" }, {
        group = lint_augroup,
        callback = function()
          lint.try_lint()
        end,
      })
    end,
  },
}
