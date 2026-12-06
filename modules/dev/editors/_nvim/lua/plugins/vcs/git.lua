---@module "lazy"
---@type LazySpec
return {
  {
    "tpope/vim-fugitive",
    cmd = {
      "G",
      "Git",
      "Gedit",
      "Gsplit",
      "Gdiffsplit",
      "Gvdiffsplit",
      "Gread",
      "Gwrite",
      "Ggrep",
      "GMove",
      "GDelete",
      "GBrowse",
    },
  },
  {
    "NeogitOrg/neogit",
    lazy = true,
    cmd = "Neogit",
    dependencies = {
      "nvim-lua/plenary.nvim",
      {
        "sindrets/diffview.nvim",
        cmd = {
          "DiffviewOpen",
          "DiffviewRefresh",
          "DiffviewLog",
          "DiffviewFileHistory",
          "DiffviewFocusFiles",
          "DiffviewToggleFiles",
        },
        opts = {
          hooks = {
            ---@diagnostic disable-next-line: unused-local
            diff_buf_read = function(bufnr)
              local o = vim.opt_local
              o.wrap = false
              o.list = false
              o.colorcolumn = { 80 }
            end,
            view_opened = function(view)
              print(("A new %s was opened on tab page %d!"):format(view.class:name(), view.tabpage))
            end,
          },
        },
      },
    },
    init = function()
      local NeogitHooks = Prequire("utils").create_augroup("NeogitHooks")

      vim.api.nvim_create_autocmd("User", {
        pattern = "NeogitPushComplete",
        group = NeogitHooks,
        callback = Prequire("neogit").close,
      })
    end,
    opts = {
      kind = "floating",
      integrations = { snacks = true },
    },
  },
  {
    "wintermute-cell/gitignore.nvim",
    cmd = "Gitignore",
  },
  {
    "lewis6991/gitsigns.nvim",
    event = "BufReadPre",
    opts = {
      signs = {
        add = { text = "+" },
        change = { text = "~" },
      },
      current_line_blame = true,
      current_line_blame_opts = {
        virt_text_pos = "right_align",
      },
      current_line_blame_formatter = "<author>, <author_time:%Y-%m-%d> - <summary> <abbrev_sha>",
    },
  },
  --[[ {

    "JoseConseco/nvim-footprints",
    branch = "feature/number-line-highlights",
    opts = {
      footprintsColor = "#d5c4a1",
      footprintsOnCurrentLine = 0,
      footprintsEasingFunction = "easeinout",
      footprintsHistoryDepth = 5,
    },
  }, ]]
}
