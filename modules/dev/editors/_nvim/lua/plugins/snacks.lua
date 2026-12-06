---@diagnostic disable: need-check-nil

local flash_on_picker = Prequire("utils.plugins.snacks").flash_on_picker

local excluded = {
  ".cache/*",
  "result/*",
  "node_modules/.*",
  ".git/.*",
  ".yarn/.*",
  ".neuron/*",
  "dist/*",
  "build/*",
  "target/*",
  "yarn.lock",
  "package%-lock.json",
  "pnpm-lock.yaml",
  ".vscode/*",
  ".next/*",
  ".vite/*",
  ".godot/*",
}

---@module "lazy"
---@type LazySpec
return {
  {
    "folke/snacks.nvim",
    priority = 1000,
    lazy = false,
    ---@type snacks.Config
    opts = {
      picker = {
        ignored = true,
        exclude = excluded,
        matcher = {
          cwd_bonus = true,
          frecency = true,
          history_bonus = true,
        },
        actions = {
          flash = flash_on_picker,
        },
        win = {
          input = {
            keys = {
              ["<Esc>"] = { "close", mode = { "n", "i" } },
              ["J"] = { "preview_scroll_down", mode = { "i", "n" } },
              ["K"] = { "preview_scroll_up", mode = { "i", "n" } },
              ["H"] = { "preview_scroll_left", mode = { "i", "n" } },
              ["L"] = { "preview_scroll_right", mode = { "i", "n" } },
              ["<a-s>"] = { "flash", mode = { "n", "i" } },
              ["s"] = { "flash" },
            },
          },
        },
        formatters = {
          file = {
            filename_first = true,
            truncate = 80,
          },
        },
        layout = {
          preset = "ivy",
          cycle = false,
        },
        layouts = {
          ivy = {
            layout = {
              box = "vertical",
              backdrop = false,
              row = -1,
              width = 0,
              height = 0.4,
              position = "bottom",
              border = "top",
              title = " {title} {live} {flags}",
              title_pos = "left",
              { win = "input", height = 1, border = "bottom" },
              {
                box = "horizontal",
                { win = "list", border = "none" },
                { win = "preview", title = "{preview}", width = 0.55, border = "left" },
              },
            },
          },
        },
      },
      --[[ image = {
        enabled = function()
          return vim.bo.filetype == "markdown"
        end,
        doc = {
          float = false,
          inline = false,
          max_width = 50,
          max_height = 30,
          wo = {
            wrap = false,
          },
        },
        convert = {
          notify = true,
          command = "magick",
        },
        img_dirs = {
          "img",
          "images",
          "assets",
          "static",
          "public",
          "media",
          "attachments",
          "archive",
          "~/Library",
          "~/Downloads",
        },
      }, ]]
    },
  },
}
