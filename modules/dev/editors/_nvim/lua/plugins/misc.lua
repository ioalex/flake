---@module "lazy"
---@type LazySpec
return {
  {
    "olimorris/persisted.nvim",
    priority = 1000,
    config = function()
      Prequire("persisted").setup({
        save_dir = vim.fn.expand(Paths.sessions),
        silent = false,
        use_git_branch = true,
        autosave = true,
        should_autosave = function()
          if vim.bo.filetype == "alpha" then
            return false
          end
          return true
        end,
        autoload = true,
        on_autoload_no_session = function()
          vim.notify("No existing session to load.")
        end,
        follow_cwd = false,
        allowed_dirs = {
          Paths.home .. "/dots",
          Paths.home .. "/Projects",
          { Paths.config, exact = true },
        },
        ignored_dirs = {
          Paths.home .. "/.config",
          Paths.home .. "/.cache",
          Paths.data,
          { "/", exact = true },
          { "/tmp", exact = true },
        },
      })
    end,
  },
  -- {
  --   "wakatime/vim-wakatime",
  --   priority = 1000,
  -- },
  {
    "cbochs/grapple.nvim",
    dependencies = { "nvim-lua/plenary.nvim" },
  },
  {
    "stevearc/oil.nvim",
    dependencies = { { "echasnovski/mini.icons", opts = {} } },
    ---@module "oil"
    ---@type oil.SetupOpts
    opts = {
      delete_to_trash = true,
      skip_confirm_for_simple_edits = true,
      view_options = {
        show_hidden = true,
      },
      keymaps = {
        ["q"] = { "actions.close", mode = "n" },
      },
    },
  },
  { "AckslD/messages.nvim", cmd = "Messages", opts = {} },
  { "nacro90/numb.nvim", event = "CmdlineEnter", opts = {} },
  {
    "saifulapm/commasemi.nvim",
    cmd = { "CommaToggle", "SemiToggle" },
    keys = {
      { "<localleader>,", desc = "Toggle comma at EOL." },
      { "<localleader>;", desc = "Toggle semicolon at EOL." },
    },
    opts = {
      leader = "<localleader>",
      keymaps = true,
      commands = true,
    },
  },
  {
    "bennypowers/nvim-regexplainer",
    keys = "gR",
    opts = {
      narrative = {
        separator = function(component)
          local sep = "\n"
          if component.depth > 0 then
            for _ = 1, component.depth do
              sep = sep .. "> "
            end
          end
          return sep
        end,
      },
    },
  },
  {
    "ethanholz/nvim-lastplace",
    opts = {
      lastplace_ignore_buftype = { "terminal", "quickfix", "nofile", "help" },
      lastplace_ignore_filetype = { "gitcommit", "gitrebase", "svn", "hgcommit" },
      lastplace_open_folds = true,
    },
  },
  {
    "catgoose/nvim-colorizer.lua",
    event = "BufReadPre",
    config = function()
      local colorizer = Prequire("colorizer")
      colorizer.setup({
        options = {
          names = false,
          RRGGBBAA = true,
          AARRGGBB = true,
          rgb_fn = true,
          hsl_fn = true,
          css = true,
          css_fn = true,
          tailwind = true,
          sass = { enable = true, parsers = { "css" } },
        },
        buftypes = {
          "*",
          "!prompt",
          "!popup",
        },
      })

      vim.defer_fn(function()
        colorizer.attach_to_buffer(0)
      end, 0)
    end,
  },
}
