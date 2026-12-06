---@diagnostic disable: need-check-nil

-------------------------------------------------------------------------------
------ VARIABLES & ENV
-------------------------------------------------------------------------------

local global, opt, func = vim.g, vim.opt, vim.fn
local enabled, disabled = 0, 1
local apply_options = Prequire("utils").apply_options
local symbols = Prequire("lib.symbols")

vim.env.LANG = func.has("unix") == 1 and "en_US.UTF-8" or "en"

local encoding = "utf-8"
local indent = 2

-------------------------------------------------------------------------------
------ OPTIONS
-------------------------------------------------------------------------------

apply_options(global, {
  loaded_perl_provider = enabled,
  loaded_python_provider = enabled,
  loaded_ruby_provider = enabled,
  python3_host_prog = Config.providers.python3,
  node_host_prog = Config.providers.node,
  tex_flavor = "latex",
})

apply_options(opt, {
  -- LANGUAGE & ENCODING
  langmenu = os.getenv("LANG"),
  encoding = encoding,
  fileencoding = encoding,
  fileformats = "unix,dos,mac",

  -- SHELL
  shell = func.executable("zsh") == 1 and "zsh" or "bash",

  -- DISPLAY
  guifont = "JetBrains Mono Nerd Font:h11",
  termguicolors = true,
  number = true,
  relativenumber = true,
  ruler = true,
  showtabline = 2,
  cursorline = true,
  showmatch = true,
  showcmd = true,
  showmode = false,
  shortmess = opt.shortmess + { c = true }, -- Do not pass messages to |ins-completion-menu|
  hidden = true,
  display = opt.display + { "lastline" },
  sidescroll = 1,
  pumheight = 10,
  cmdheight = 0,
  laststatus = 3,
  errorformat = opt.errorformat + { "%f:%l:%c%p%m" },
  splitbelow = true,
  splitright = true,
  scrolloff = 8,
  sidescrolloff = 15,
  winborder = "rounded",

  -- FUNCTIONALITY
  mouse = "nv",
  backspace = { "indent", "eol", "start" },
  belloff = "all",
  updatetime = 300,
  timeout = true,
  timeoutlen = 500,
  confirm = true,

  -- SPELLCHECK
  spell = false,
  spelllang = { "en_au" },
  spellcapcheck = "",
  spellfile = Config.spellfile,

  -- FILES
  conceallevel = 0,
  wrap = false,
  whichwrap = opt.whichwrap + "<>hl",
  linebreak = true,
  iskeyword = opt.iskeyword + { "-" }, -- Treat dash separated words as a word text object
  formatoptions = opt.formatoptions - { "cro" },
  textwidth = 80,
  nrformats = opt.nrformats - { "octal" },

  -- FOLDS
  foldenable = true,
  foldcolumn = "0",
  foldlevel = 99,
  foldlevelstart = 99,
  foldnestmax = 3,
  foldmethod = "expr",
  foldexpr = "v:lua.vim.treesitter.foldexpr()",
  diffopt = opt.diffopt + "foldcolumn:0",

  -- INDENTATION
  smartindent = true,
  autoindent = true,
  breakindent = true,
  smarttab = true,
  expandtab = true,
  shiftround = true,
  tabstop = indent,
  softtabstop = indent,
  shiftwidth = indent,
  indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()",

  -- SEARCHING
  incsearch = true,
  hlsearch = true,
  ignorecase = true,
  smartcase = true,
  magic = true,
  grepprg = "rg --vimgrep --follow",
  grepformat = "%f:%l:%c:%m",

  -- SESSIONS
  sessionoptions = "buffers,curdir,folds,globals,tabpages,winpos,winsize",

  -- WILDMENU & COMPLETION
  complete = opt.complete - { "i" }, -- Avoid completion result pollution
  completeopt = { "menu", "menuone", "noselect" },
  wildmenu = true,
  wildmode = { "longest", "list" },
  wildignorecase = true,
})

-- SYMBOLS
opt.list = true
opt.listchars:append({
  eol = symbols.whitespace.Eol,
  tab = symbols.whitespace.Tab,
  trail = symbols.whitespace.Trail,
})

-- File patterns that are ignored when expanding wildcards / completing file or directory names
opt.wildignore = [[
.git,.hg,.svn
*/node_modules/*, _site,*/__pycache__/, *.pyc
*.aux,*.out,*.toc
*.o, *~, *.obj,*.exe,*.dll,*.manifest,*.rbc,*.class
*.ai,*.bmp,*.gif,*.ico,*.jpg,*.jpeg,*.png,*.psd,*.webp
*.avi,*.divx,*.mp4,*.webm,*.mov,*.m2ts,*.mkv,*.vob,*.mpg,*.mpeg
*.mp3,*.oga,*.ogg,*.wav,*.flac
*.eot,*.otf,*.ttf,*.woff
*.doc,*.pdf,*.cbr,*.cbz
*.zip,*.tar.gz,*.tar.bz2,*.rar,*.tar.xz,*.kgb
*.swp,.lock,.DS_Store,._*
]]

-------------------------------------------------------------------------------
------ SWAPFILES, BACKUPS & UNDO HISTORY
-------------------------------------------------------------------------------

if Config.temp_dir then
  apply_options(opt, {
    directory = Config.temp_files.swap_dir,
    backupdir = Config.temp_files.backup_dir,
    backupcopy = "yes",
    undodir = Config.temp_files.undo_dir,
    undolevels = 10000,
    undofile = true,
  })
else
  for _, option in ipairs({ "swapfile", "backup", "writebackup" }) do
    opt[option] = false
  end
end

-------------------------------------------------------------------------------
------ CLIPBOARD
-------------------------------------------------------------------------------

local osc52 = Prequire("vim.ui.clipboard.osc52")

global.clipboard = {
  name = "OSC 52",
  copy = {
    ["+"] = osc52.copy("+"),
    ["*"] = osc52.copy("*"),
  },
  paste = {
    ["+"] = osc52.paste("+"),
    ["*"] = osc52.paste("*"),
  },
}
opt.clipboard = "unnamedplus"

-------------------------------------------------------------------------------
------ MISCELLANEOUS
-------------------------------------------------------------------------------

----------- DISABLE UNUSED IN-BUILT PLUGINS

for _, plugin in pairs({
  "2html_plugin",
  "getscript",
  "getscriptPlugin",
  "gzip",
  "logipat",
  "matchit",
  "matchparen",
  "netrw",
  "netrwFileHandlers",
  "netrwPlugin",
  "netrwSettings",
  "rrhelper",
  "spec",
  "spellfile",
  "spellfile_plugin",
  "tar",
  "tarPlugin",
  "vimball",
  "vimballPlugin",
  "zip",
  "zipPlugin",
  "health",
  "man",
  "rplugin",
  "shada",
  "tohtml",
  "tutor",
}) do
  global["loaded_" .. plugin] = disabled
end

----------- PREVENT GLOBAL OPTIONS FROM OVERRIDING ANY CHANGES TO VIMRC/INIT.VIM

opt.viewoptions:remove("options")
