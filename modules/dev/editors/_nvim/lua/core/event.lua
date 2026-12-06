local opt, api, cmd, notify = vim.opt_local, vim.api, vim.cmd, vim.notify
local utils = Prequire("utils")
local setf = Prequire("utils.filetype").setf
local create_autocmd = api.nvim_create_autocmd
local create_augroup = utils.create_augroup
local create_autocmds = utils.create_autocmds

-------------------------------------------------------------------------------
------ AUTOCOMMANDS
-------------------------------------------------------------------------------

local BufCheck = create_augroup("BufCheck")

local buffer_dict = {
  BufEnter = {
    {
      group = BufCheck,
      pattern = "*",
      desc = "Update a buffer's contents on focus if it has changed outside of Vim.",
      command = "checktime",
    },
    {
      group = BufCheck,
      pattern = "*",
      desc = "Automatically close the quickfix window if it is the last window.",
      callback = function()
        if vim.o.buftype == "quickfix" then
          if vim.fn.winbufnr(2) == -1 then
            cmd([[quit!]])
          end
        end
      end,
      once = true,
    },
  },
  BufWritePre = {
    {
      group = BufCheck,
      pattern = "*",
      desc = "Strip trailing whitespace on file write.",
      callback = Prequire("utils.misc").strip_trailing_whitespaces,
    },
    {
      group = BufCheck,
      pattern = "*",
      desc = "Create missing directories on file write: mkdir -p.",
      callback = function(t)
        local dirname = vim.fs.dirname(t.match)
        vim.loop.fs_mkdir(dirname, tonumber("0755", 8))
      end,
    },
  },
  FocusGained = {
    {
      group = BufCheck,
      pattern = "*",
      desc = "Update a buffer's contents on focus if it has changed outside of Vim.",
      command = "checktime",
    },
  },
}

local Filetype = create_augroup("Filetype")

local filetype_dict = {
  BufEnter = {
    {
      group = Filetype,
      pattern = "*",
      desc = "Set unknown file(s) filetype as 'text'.",
      callback = function()
        if vim.bo.filetype == "" then
          setf("text")
        end
      end,
    },
    {
      group = Filetype,
      pattern = "term://*",
      desc = "Start terminal in Insert mode and disable line numbers & signcolumn.",
      callback = function()
        opt.filetype = "terminal"
        opt.number = false
        opt.signcolumn = "no"
        api.nvim_command("startinsert | set winfixheight")
      end,
    },
  },
  BufNewFile = {
    {
      group = Filetype,
      pattern = { "gitcommit", "*.txt", "*.text", "*.md", "*.markdown", ".markdn", ".mdown", "*.tex" },
      desc = "Enable spellcheck on git messages, text, markdown and latex filetypes.",
      callback = function()
        opt.spell = true
      end,
    },
  },
  BufRead = {
    {
      group = Filetype,
      pattern = { "gitcommit", "*.txt", "*.text", "*.md", "*.markdown", ".markdn", ".mdown", "*.tex" },
      desc = "Enable spellcheck on git messages, text, markdown and latex filetypes.",
      callback = function()
        opt.spell = true
      end,
    },
  },
  BufWritePre = {
    {
      group = Filetype,
      pattern = { "/tmp/*", "gitcommit", "COMMIT_EDITMSG", "MERGE_MSG", "*.tmp", "*.bak" },
      desc = "Disable writing undofile for specific filetypes.",
      callback = function()
        opt.undofile = false
      end,
    },
  },
  FileType = {
    {
      group = Filetype,
      pattern = { "gitcommit", "gitrebase" },
      desc = "Start git messages in Insert mode.",
      command = "startinsert | 1",
    },
    {
      group = Filetype,
      pattern = {
        "qf",
        "help",
        "man",
        "pager",
        "fugitive",
        "lspinfo",
        "text",
      },
      desc = "Close common prompts with 'q'.",
      callback = function()
        utils.nmap("q", function()
          api.nvim_win_close(0, false)
        end, { buffer = true, desc = "[AUTOCMD]: Close buffer" })

        utils.nmap("<esc>", function()
          api.nvim_win_close(0, false)
        end, { buffer = true, desc = "[AUTOCMD]: Close buffer" })

        opt.buflisted = false
      end,
    },
  },
  TermOpen = {
    {
      group = Filetype,
      pattern = "*",
      desc = "Start terminal in Insert mode and disable line numbers & signcolumn.",
      callback = function()
        opt.filetype = "terminal"
        opt.number = false
        opt.signcolumn = "no"
        api.nvim_command("startinsert | set winfixheight")
      end,
    },
  },
}

local Visual = create_augroup("Visual")

local visual_dict = {
  InsertEnter = {
    {
      group = Visual,
      pattern = "*",
      desc = "Disable relative line numbers in Insert mode.",
      callback = function()
        api.nvim_set_option_value("relativenumber", false, {})
      end,
    },
    {
      group = Visual,
      pattern = "*",
      desc = "Disable search highlighting in Insert mode.",
      callback = function()
        opt.hlsearch = false
      end,
    },
  },
  InsertLeave = {
    {
      group = Visual,
      pattern = "*",
      desc = "Use relative line numbers in Normal mode.",
      callback = function()
        api.nvim_set_option_value("relativenumber", true, {})
      end,
    },
  },
  TextYankPost = {
    {
      group = Visual,
      pattern = "*",
      desc = "Highlight yank-ed lines.",
      callback = function()
        local opts = { higroup = "IncSearch", timeout = 400, on_visual = true }
        vim.highlight.on_yank(opts)
      end,
    },
  },
  VimResized = {
    {
      group = Visual,
      pattern = "*",
      desc = "Resize windows proportionally.",
      command = "wincmd =",
    },
  },
}

local Misc = create_augroup("Misc")

local aucmd_dict = {
  BufWritePost = {
    {
      group = Misc,
      pattern = Paths.config .. "/{*.vim,*.lua,*.yaml,vimrc}",
      desc = "Reload vim config automatically.",
      callback = function()
        cmd("source $MYVIMRC | redraw")
        notify("reloaded vimrc", vim.lsp.log_levels.INFO)
      end,
    },
  },
}

create_autocmds(buffer_dict)
create_autocmds(filetype_dict)
create_autocmds(visual_dict)
create_autocmds(aucmd_dict)

vim.filetype.add({
  extension = {
    njk = "jinja",
    nunjs = "jinja",
    nunjucks = "jinja",
    mdx = "mdx",
  },
  filename = {
    [".ecrc"] = "json",
    pythonrc = "python",
    zathurarc = "config",
  },
  pattern = {
    ["${XDG_CONFIG_HOME}/shell/functions"] = "sh",
  },
})

-------------------------------------------------------------------------------
------ PLUGINS
-------------------------------------------------------------------------------

local AlphaDisableFolding = create_augroup("AlphaDisableFolding")

create_autocmd({ "FileType" }, {
  group = AlphaDisableFolding,
  pattern = "alpha",
  desc = "Disable folding on Alpha buffer.",
  command = "setlocal nofoldenable",
})

local AlphaHideUI = create_augroup("AlphaHideUI")

create_autocmd({ "FileType" }, {
  group = AlphaHideUI,
  pattern = "alpha",
  desc = "Disable tabline, statusline & ruler on Alpha buffer.",
  callback = function()
    opt.showtabline = 0
    opt.laststatus = 0
    opt.ruler = false
  end,
})

create_autocmd({ "BufUnload" }, {
  group = AlphaHideUI,
  buffer = api.nvim_get_current_buf(),
  desc = "Enable tabline, statusline & ruler once unloading Alpha buffer.",
  callback = function()
    opt.showtabline = 2
    opt.laststatus = 3
    opt.ruler = true
  end,
})

local PersistedHooks = create_augroup("PersistedHooks")

create_autocmd({ "User" }, {
  pattern = "PersistedSavePre",
  group = PersistedHooks,
  callback = function()
    cmd("bw -MINIMAP-")
    api.nvim_exec_autocmds("User", { pattern = "SessionSavePre" })
  end,
})

create_autocmd({ "User" }, {
  pattern = "PersistedLoadPost",
  group = PersistedHooks,
  callback = function()
    notify("Previous session loaded.")
  end,
})

create_autocmd({ "User" }, {
  pattern = "PersistedSavePost",
  group = PersistedHooks,
  callback = function()
    notify("Session saved.")
  end,
})
