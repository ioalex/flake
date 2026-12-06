---@diagnostic disable: need-check-nil

local symbols = Prequire("lib.symbols")

---@module "lazy"
---@type LazySpec
return {
  { "folke/which-key.nvim", keys = { "<leader>", '"', "'", "`" }, opts = {} },
  { "lcheylus/overlength.nvim" },
  {
    "folke/twilight.nvim",
    cmd = { "Twilight", "TwilightEnable", "TwilightDisable" },
    opts = {
      dimming = {
        inactive = true,
      },
      exclude = { "text" },
    },
  },
  {
    "folke/trouble.nvim",
    cmd = { "Trouble" },
    dependencies = "nvim-tree/nvim-web-devicons",
    opts = {
      auto_open = false,
      auto_close = true,
      auto_preview = true,
      focus = true,
      --[[ action_keys = {
        action_keys = {
          close = "q",
          cancel = "<esc>",
          refresh = "r",
        },
      }, ]]
    },
    {
      "folke/zen-mode.nvim",
      cmd = "ZenMode",
      opts = {
        window = {
          options = {
            signcolumn = "no",
            number = false,
            relativenumber = false,
            cursorline = true,
            cursorcolumn = false,
            foldcolumn = "0",
            list = false,
          },
        },
        plugins = {
          gitsigns = { enabled = true },
          tmux = { enabled = true },
        },
        on_open = function()
          vim.cmd("IBLDisable")
        end,
        on_close = function()
          vim.cmd("IBLEnable")
        end,
      },
    },
    {
      "lukas-reineke/indent-blankline.nvim",
      main = "ibl",
      event = "BufReadPre",
      init = function()
        local hooks = Prequire("ibl.hooks")
        hooks.register(hooks.type.HIGHLIGHT_SETUP, function()
          vim.api.nvim_set_hl(0, "RainbowYellow", { fg = "#E5C07B" })
          vim.api.nvim_set_hl(0, "RainbowBlue", { fg = "#61AFEF" })
          vim.api.nvim_set_hl(0, "RainbowOrange", { fg = "#D19A66" })
          vim.api.nvim_set_hl(0, "RainbowGreen", { fg = "#98C379" })
          vim.api.nvim_set_hl(0, "RainbowViolet", { fg = "#C678DD" })
          vim.api.nvim_set_hl(0, "RainbowCyan", { fg = "#56B6C2" })
        end)

        Prequire("ibl").setup({
          indent = {
            char = { "|", "¦", "┆", "┊" },
          },
          scope = { highlight = Prequire("config").highlights },
          exclude = {
            filetypes = {
              "help",
              "packer",
              "alpha",
              "man",
              "norg",
              "undotree",
            },
            buftypes = { "terminal", "nofile" },
          },
        })

        hooks.register(hooks.type.SCOPE_HIGHLIGHT, hooks.builtin.scope_highlight_from_extmark)
      end,
    },
    {
      "m4xshen/smartcolumn.nvim",
      event = "InsertEnter",
      opts = {
        disabled_filetypes = { "help", "text", "markdown", "telekasten", "mdx", "lazy", "mason", "alpha", "lspinfo" },
        custom_colorcolumn = { lua = "120", ruby = "120", java = { "180", "200" }, gdscript = "100" },
      },
    },
    {
      "goolord/alpha-nvim",
      event = "VimEnter",
      dependencies = { "nvim-tree/nvim-web-devicons" },
      cond = function()
        if vim.g.persisted_exists == true then
          return false
        else
          return true
        end
      end,
      config = function()
        local dashboard = Prequire("alpha.themes.dashboard")
        local utils = Prequire("utils.plugins.alpha")
        local button = utils.button

        local buttons = {
          button("e", symbols.ui.NewFile, "New file", "<cmd>ene <BAR> startinsert<CR>"),
          button("s", symbols.ui.Session, "Load session", "<cmd>SessionLoad<CR>"),
          button("f", symbols.ui.Search, "Find file", function()
            Snacks.picker.files({
              finder = "files",
              format = "file",
              show_empty = true,
              supports_live = true,
            })
          end),
          button("w", symbols.ui.Word, "Find word", function()
            Snacks.picker.grep({
              finder = "grep",
              regex = true,
              format = "file",
              show_empty = true,
              live = true,
              supports_live = true,
            })
          end),
          button("c", symbols.ui.Gear, "Settings", "<cmd>e $MYVIMRC<CR>"),
          button("S", symbols.ui.Sync, "Update plugins", "<cmd>Lazy<CR>"),
          button("h", symbols.ui.Health, "Check health", "<cmd>checkhealth<CR>"),
          button("q", symbols.ui.Close, "Quit", "<cmd>qa<CR>"),
        }

        dashboard.section.header.val = utils.get_header.random
        dashboard.section.buttons.val = buttons
        -- dashboard.section.footer.val = utils.footer
        dashboard.config.layout[1].val = 2

        Prequire("alpha").setup(dashboard.config)
      end,
    },
    {
      "leath-dub/snipe.nvim",
      keys = {
        {
          "<leader>fb",
          function()
            Prequire("snipe").open_buffer_menu()
          end,
          desc = "SNIPE: Open Snipe buffer menu",
        },
      },
      opts = {
        ui = {
          position = "topright",
          ---@type vim.api.keyset.win_config
          open_win_override = {
            title = "buffers",
            border = "rounded",
          },
        },
      },
    },
    {
      "nvim-lualine/lualine.nvim",
      dependencies = {
        { "nvim-tree/nvim-web-devicons" },
        {
          "SmiteshP/nvim-navic",
          dependencies = "neovim/nvim-lspconfig",
          opts = {
            icons = {
              ["Class"] = symbols.kind.Class .. " ",
              ["Function"] = symbols.kind.Function .. " ",
              ["Method"] = symbols.kind.Method .. " ",
            },
          },
        },
      },
      config = function()
        -- local navic = Prequire("nvim-navic")
        Prequire("lualine").setup({
          options = {
            theme = "gruvbox-material",
            globalstatus = true,
          },
          sections = {
            lualine_a = { "mode" },
            lualine_b = {
              "branch",
              "diff",
              "diagnostics",
              {
                function()
                  local key = Prequire("grapple").key()
                  return symbols.misc.Tag .. " [" .. key .. "]"
                end,
                cond = Prequire("grapple").exists,
              },
            },
            lualine_c = {
              "filename",
              -- {
              --   function()
              --     return Prequire("utils.plugins.navic").get_formatted_navic()
              --   end,
              --   cond = function()
              --     return navic.is_available()
              --   end,
              -- },
            },
            lualine_x = { "encoding", "fileformat", "filetype" },
            lualine_y = {
              {
                "searchcount",
                maxcount = 999,
                timeout = 500,
              },
              "progress",
            },
            lualine_z = {
              "location",
            },
          },
          inactive_sections = {
            lualine_c = { "filename" },
            lualine_x = { "location" },
          },
        })
      end,
    },
  },
}
