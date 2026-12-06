---@diagnostic disable: need-check-nil

local symbols = Prequire("lib.symbols")
local paths = Prequire("lib.paths")

---@module "lazy"
---@type LazySpec
return {
  {
    "saghen/blink.cmp",
    event = "InsertEnter",
    dependencies = {
      {
        "xzbdmw/colorful-menu.nvim",
        opts = {},
      },
      {
        "L3MON4D3/LuaSnip",
        version = "v2.*",
        build = "make install_jsregexp",
        dependencies = {
          {
            "rafamadriz/friendly-snippets",
            config = function()
              local luasnip = Prequire("luasnip")
              luasnip.config.setup({
                history = true,
                enable_autosnippets = true,
                store_selection_keys = "<Tab>",
                updateevents = "TextChanged,TextChangedI",
              })

              local vscode_snippets = Prequire("luasnip.loaders.from_vscode")
              local filetype = vim.bo.filetype

              vscode_snippets.lazy_load()
              vscode_snippets.lazy_load({ paths = { paths.snippets } })

              luasnip.filetype_extend("c", { "cdoc" })
              luasnip.filetype_extend("cpp", { "cppdoc" })
              luasnip.filetype_extend("csharp", { "csharpdoc" })

              if vim.fn.argc() > 0 and filetype ~= "" then
                vscode_snippets.load({ include = { filetype } })
              end
            end,
          },
        },
      },
    },
    version = "1.*",
    ---@module "blink.cmp"
    ---@type blink.cmp.Config
    opts = {
      enabled = function()
        local filetype = vim.bo[0].filetype
        if filetype == "snacks_picker_input" then
          return false
        end
        return true
      end,
      keymap = { preset = "enter" },
      appearance = {
        nerd_font_variant = "mono",
      },
      completion = {
        menu = {
          border = "rounded",
          draw = {
            columns = { { "kind_icon" }, { "label", gap = 1 } },
            components = {
              label = {
                text = function(ctx)
                  return Prequire("colorful-menu").blink_components_text(ctx)
                end,
                highlight = function(ctx)
                  return Prequire("colorful-menu").blink_components_highlight(ctx)
                end,
              },
            },
          },
        },
        documentation = { auto_show = true, auto_show_delay_ms = 500, window = { border = "single" } },
      },
      cmdline = {
        enabled = true,
        completion = {
          menu = {
            auto_show = true,
          },
        },
      },
      snippets = { preset = "luasnip" },
      signature = {
        enabled = true,
        window = {
          border = "rounded",
        },
      },
      sources = {
        default = { "lsp", "path", "snippets", "buffer" },
        providers = {
          lsp = {
            name = "lsp",
            enabled = true,
            module = "blink.cmp.sources.lsp",
            min_keyword_length = 2,
            score_offset = 90,
            transform_items = function(ctx, items)
              for _, item in ipairs(items) do
                item.kind_icon = symbols.cmp.nvim_lsp
                item.kind_name = "LSP"
              end
              return items
            end,
          },
          path = {
            name = "path",
            enabled = true,
            module = "blink.cmp.sources.path",
            score_offset = 25,
            fallbacks = { "snippets", "buffer" },
            transform_items = function(ctx, items)
              for _, item in ipairs(items) do
                item.kind_icon = symbols.cmp.path
                item.kind_name = "path"
              end
              return items
            end,
            opts = {
              trailing_slash = false,
              label_trailing_slash = true,
              get_cwd = function(context)
                return vim.fn.expand(("#%d:p:h"):format(context.bufnr))
              end,
              show_hidden_files_by_default = true,
            },
          },
          buffer = {
            name = "buffer",
            enabled = true,
            module = "blink.cmp.sources.buffer",
            min_keyword_length = 2,
            max_items = 3,
            score_offset = 15,
            transform_items = function(ctx, items)
              for _, item in ipairs(items) do
                item.kind_icon = symbols.cmp.buffer
                item.kind_name = "buffer"
              end
              return items
            end,
          },
          snippets = {
            name = "snippets",
            enabled = true,
            module = "blink.cmp.sources.snippets",
            max_items = 15,
            score_offset = 85,
            transform_items = function(ctx, items)
              for _, item in ipairs(items) do
                item.kind_icon = symbols.cmp.luasnip
                item.kind_name = "snippets"
              end
              return items
            end,
          },
        },
      },
      fuzzy = { implementation = "prefer_rust_with_warning" },
    },
    opts_extend = { "sources.default" },
  },
  {
    "windwp/nvim-autopairs",
    event = "InsertEnter",
    opts = {
      enable_check_bracket_line = false,
      ignored_next_char = "[%w%.]",
      check_ts = true,
      ts_config = {
        lua = { "string", "source" },
        javascript = { "string", "template_string" },
        java = false,
        php = false,
      },
      disable_filetype = { "snacks_picker_input" },
    },
  },
}
