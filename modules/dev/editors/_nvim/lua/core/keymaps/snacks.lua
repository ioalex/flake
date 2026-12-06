---@diagnostic disable: need-check-nil

local flash_on_picker = Prequire("utils.plugins.snacks").flash_on_picker

local function nmap(lhs, rhs, desc)
  if desc then
    desc = "[SNACKS]: " .. desc
  end

  Prequire("utils").nmap(lhs, rhs, { desc = desc })
end

local snacks_mappings = {
  ["ff"] = {
    function()
      Snacks.picker.files({
        finder = "files",
        format = "file",
        show_empty = true,
        hidden = true,
        ignored = false,
        follow = false,
        supports_live = true,
        layout = {
          cycle = true,
        },
      })
    end,
    "Find files.",
  },

  ["<Leader>fc"] = {
    function()
      Snacks.picker.files({
        cwd = Paths.config,
        finder = "files",
        format = "file",
        show_empty = true,
        hidden = true,
        ignored = false,
        follow = false,
        supports_live = true,
        layout = {
          cycle = true,
        },
      })
    end,
    "Find config files.",
  },

  ["<Leader>fd"] = {
    function()
      Snacks.picker.files({
        cwd = Paths.home .. "/dots",
        finder = "files",
        format = "file",
        show_empty = true,
        hidden = true,
        ignored = false,
        follow = false,
        supports_live = true,
        layout = {
          cycle = true,
        },
      })
    end,
    "Find dotfiles.",
  },

  ["<Leader>fg"] = {
    function()
      Snacks.picker.grep({
        finder = "grep",
        regex = true,
        format = "file",
        show_empty = true,
        hidden = true,
        ignored = false,
        follow = false,
        live = true,
        supports_live = true,
        layout = {
          cycle = true,
        },
      })
    end,
    "Search through project file grep results.",
  },

  ["<Leader>fr"] = {
    function()
      Snacks.picker.keymaps({ layout = "vertical" })
    end,
    "Search keymaps.",
    layout = {
      cycle = true,
    },
  },

  ["<Leader><Leader>"] = {
    function()
      Snacks.picker.recent({
        finder = "recent_files",
        format = "file",
        paths = {
          [Paths.data] = false,
          [Paths.cache] = false,
          [Paths.state] = false,
        },
        layout = {
          cycle = true,
        },
      })
    end,
    "Search through recently visited files, ranked by frecency.",
  },

  ["<Leader>pp"] = {
    function()
      Snacks.picker.projects({ layout = { preset = "vertical", cycle = true } })
    end,
    "Find projects.",
  },

  ["<Leader>x"] = {
    function()
      Snacks.picker.buffers({
        on_show = function(picker)
          vim.cmd.stopinsert()
          vim.schedule(function()
            flash_on_picker(picker)
          end)
        end,
        finder = "buffers",
        format = "buffer",
        hidden = false,
        unloaded = true,
        current = true,
        sort_lastused = true,
        win = {
          input = {
            keys = {
              ["d"] = "bufdelete",
            },
          },
          list = { keys = { ["d"] = "bufdelete" } },
        },
      })
    end,
    "Find buffers.",
  },

  ["<Leader>u"] = {
    function()
      Snacks.picker.undo({})
    end,
    "Undo picker.",
  },
}

for keys, mapping in pairs(snacks_mappings) do
  nmap(keys, mapping[1], mapping[2])
end
