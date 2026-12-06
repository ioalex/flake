---@diagnostic disable: need-check-nil

-------------------------------------------------------------------------------
------ VARIABLES
-------------------------------------------------------------------------------

local utils = Prequire("utils")

local pasta = Prequire("pasta.mapping")
local textcase = Prequire("textcase")
local align = Prequire("align")

local function nmap(lhs, rhs, desc)
  utils.nmap(lhs, rhs, { desc = desc })
end

local function cmd_map(lhs, rhs, desc)
  utils.cmd_nmap(lhs, rhs, { desc = desc })
end

local function imap(lhs, rhs, desc)
  utils.imap(lhs, rhs, { desc = desc })
end

local function xmap(lhs, rhs, desc)
  utils.xmap(lhs, rhs, { desc = desc })
end

local function vmap(lhs, rhs, desc)
  utils.vmap(lhs, rhs, { desc = desc })
end

Prequire("core.keymaps.snacks")

vmap(";", ":", "Call a command in the cmdline using ';'.")

-------------------------------------------------------------------------------
------ NORMAL MODE
-------------------------------------------------------------------------------

local normal_mappings = {
  ["<Space>"] = { "<Nop>", "Leader key." },
  ["<Space>R"] = {
    function()
      local session = Paths.state .. "/restart_session.vim"
      vim.cmd("mksession! " .. vim.fn.fnameescape(session))
      vim.cmd("restart source " .. vim.fn.fnameescape(session))
    end,
    "Restart Neovim.",
  },
  ["<C-h>"] = { "<C-w>h", "Move the cursor to the left window." },
  ["<C-j>"] = { "<C-w>j", "Move the cursor to the window below." },
  ["<C-k>"] = { "<C-w>k", "Move the cursor to the window above." },
  ["<C-l>"] = { "<C-w>l", "Move the cursor to the right window." },
  ["0"] = { Prequire("utils.misc").toggle_zero, "Toggle between 0 & ^." },
  ["H"] = { "^", "Move the cursor to the first non-empty character of the line." },
  ["L"] = { "$", "Move the cursor to the end of the line." },
  ["<S-Left>"] = { "b", "Move to the previous occuring word." },
  ["<S-Right>"] = { "w", "Move to the next occuring word." },
  ["tf"] = { Prequire("utils.misc").toggle_bool, "Toggle boolean word - true/false." },
  ["-"] = { Prequire("oil").open, "[OIL]: Open parent directory." },
  -- ["<Leader>t"] = { Prequire("grapple").popup_tags, "[GRPLE]: Open Grapple anonymous tags popup." },
  ["<leader>cd"] = {
    "<cmd>cd %:p:h<CR><cmd>pwd<CR>",
    "Change the current working directory to the location of the file.",
  },
  ["p"] = { pasta.p, "[PASTA]: Yank/Paste with Pasta." },
  ["P"] = { pasta.P, "[PASTA]: Yank/Paste with Pasta." },
  ["ses"] = {
    function()
      textcase.current_word("to_snake_case")
    end,
    "[TXTCASE]: Convert to snake case.",
  },
  ["sec"] = {
    function()
      textcase.current_word("to_camel_case")
    end,
    "[TXTCASE]: Convert to camel case.",
  },
  ["se-"] = {
    function()
      textcase.current_word("to_dash_case")
    end,
    "[TXTCASE]: Convert to dash case.",
  },
  ["seu"] = {
    function()
      textcase.current_word("to_constant_case")
    end,
    "[TXTCASE]: Convert to constant case.",
  },
  ["sep"] = {
    function()
      textcase.current_word("to_pascal_case")
    end,
    "[TXTCASE]: Convert to pascal case.",
  },
  ["set"] = {
    function()
      textcase.current_word("to_title_case")
    end,
    "[TXTCASE]: Convert to title case.",
  },
  ["sef"] = {
    function()
      textcase.current_word("to_path_case")
    end,
    "[TXTCASE]: Convert to path case.",
  },
  ["sos"] = {
    function()
      textcase.operator("to_snake_case")
    end,
    "[TXTCASE]: Convert to snake case.",
  },
  ["soc"] = {
    function()
      textcase.operator("to_camel_case")
    end,
    "[TXTCASE]: Convert to camel case.",
  },
  ["so-"] = {
    function()
      textcase.operator("to_dash_case")
    end,
    "[TXTCASE]: Convert to dash case.",
  },
  ["sou"] = {
    function()
      textcase.operator("to_constant_case")
    end,
    "[TXTCASE]: Convert to constant case.",
  },
  ["sop"] = {
    function()
      textcase.operator("to_pascal_case")
    end,
    "[TXTCASE]: Convert to pascal case.",
  },
  ["sot"] = {
    function()
      textcase.operator("to_title_case")
    end,
    "[TXTCASE]: Convert to title case.",
  },
  ["sof"] = {
    function()
      textcase.operator("to_path_case")
    end,
    "[TXTCASE]: Convert to path case.",
  },
  ["gaw"] = {
    function()
      align.operator(align.align_to_string, {
        preview = true,
        regex = false,
      })
    end,
    "[ALIGN]: Align paragraph to string.",
  },
  ["gaa"] = {
    function()
      align.operator(align.align_to_string, {
        preview = true,
        regex = false,
      })
    end,
    "[ALIGN]: Align paragraph to 1 character.",
  },
  ["<C-w>z"] = { "<C-w>|<C-w>_", "Set a fullscreen view of buffer." },
  [";"] = { ":", "Call a command in the cmdline using ';'." },

  -- DISABLE
  ["<C-z>"] = { "<Nop>", "Disable suspending terminal via Ctrl-Z." },
  ["q"] = { "<Nop>", "Disable recording." },
}

local cmd_mappings = {
  ["<Up>"] = { "resize -2", "Resize the current window two columns up." },
  ["<Down>"] = { "resize +2", "Resize the current window two columns down." },
  ["<Left>"] = { "vertical resize -2", "Resize the current window two rows to the right." },
  ["<Right>"] = { "vertical resize +2", "Resize the current window two rows to the left." },
  -- ["<A-,>"] = { "BufferPrevious", "[BARBAR]: Return to the previous buffer." },
  -- ["<A-.>"] = { "BufferNext", "[BARBAR]: Go to the next buffer." },
  --[[ ["<A-<>"] = { "BufferMovePrevious", "[BARBAR]: Re-order buffer to previous." }, ]]
  --[[ ["<A->>"] = { "BufferMoveNext", "[BARBAR]: Re-order buffer to the next." }, ]]
  -- ["<A-1>"] = { "BufferGoto 1", "[BARBAR]: Go to buffer number <1>." },
  -- ["<A-2>"] = { "BufferGoto 2", "[BARBAR]: Go to buffer number <2>." },
  -- ["<A-3>"] = { "BufferGoto 3", "[BARBAR]: Go to buffer number <3>." },
  -- ["<A-4>"] = { "BufferGoto 4", "[BARBAR]: Go to buffer number <4>." },
  -- ["<A-5>"] = { "BufferGoto 5", "[BARBAR]: Go to buffer number <5>." },
  -- ["<A-6>"] = { "BufferGoto 6", "[BARBAR]: Go to buffer number <6>." },
  -- ["<A-7>"] = { "BufferGoto 7", "[BARBAR]: Go to buffer number <7>." },
  -- ["<A-8>"] = { "BufferGoto 8", "[BARBAR]: Go to buffer number <8>." },
  -- ["<A-9>"] = { "BufferLast", "[BARBAR]: Go to the last buffer." },
  --[[ ["<A-p>"] = { "BufferPin", "[BARBAR]: Pin the current buffer." }, ]]
  -- ["<A-w>"] = { "BufferClose", "[BARBAR]: Close the current buffer." },
  -- ["<A-d>"] = { "BufferCloseAllButCurrent", "[BARBAR]: Close all buffers but current." },
  -- ["<Leader>bb"] = { "BufferOrderByBufferNumber", "[BARBAR]: Sort buffers by buffer number." },
  -- ["<Leader>bd"] = { "BufferOrderByDirectory", "[BARBAR]: Sort buffers by directory." },
  -- ["<Leader>bl"] = { "BufferOrderByLanguage", "[BARBAR]: Sort buffers by language." },
  --[[ ["<leader>w"] = { "up", "Write to buffer if contents have been updated." }, ]]
  ["<C-s>"] = { "up", "Write to buffer if contents have been updated." },
  ["<C-c>"] = { ":%y+<CR>", "Copy file contents." },
  ["<C-q>"] = { "q!", "Force quit Vim." },
  ["<Leader>mm"] = { "MinimapToggle", "[MINIMAP]: Toggle Minimap." },
  ["tt"] = { ":Trouble diagnostics toggle", "[TROUBLE]: Toggle Trouble." },
  ["<Leader>b"] = { "Gitsigns toggle_current_line_blame", "[GSIGNS]: Toggle current line blame." },
  ["<Leader>zm"] = { "ZenMode", "[ZENMODE]: Toggle Zen mode." },
  ["<Leader>il"] = { "IBLToggle", "[IBL]: Toggle indent lines." },
  ["gcn"] = { "lua require('neogen').generate()", "[NEOGEN]: Generate annotations via Neogen." },
  ["<Leader>gg"] = { "Neogit", "[NEOGIT]: Show Neogit UI." },
}

-------------------------------------------------------------------------------
------ VISUAL MODE
-------------------------------------------------------------------------------

local visual_mappings = {
  ["H"] = { "^", "Move the cursor to the first non-empty character of the line." },
  ["L"] = { "$", "Move the cursor to the end of the line." },
  ["p"] = { pasta.p, "[PASTA]: Yank/Paste with Pasta." },
  ["P"] = { pasta.P, "[PASTA]: Yank/Paste with Pasta." },
  ["aa"] = {
    function()
      align.align_to_char({
        preview = true,
        length = 1,
      })
    end,
    "[ALIGN]: Align to 1 character.",
  },
  ["ad"] = {
    function()
      align.align_to_char({
        preview = true,
        length = 2,
      })
    end,
    "[ALIGN]: Align to 2 characters.",
  },
  ["aw"] = {
    function()
      align.align_to_string({
        preview = true,
        regex = false,
      })
    end,
    "[ALIGN]: Align to string.",
  },
  ["ar"] = {
    function()
      align.align_to_string({
        preview = true,
        regex = true,
      })
    end,
    "[ALIGN]: Align to Vim regex.",
  },

  -- DISABLE
  ["<Up>"] = { "<Nop>", "Disable up arrow key in Visual mode." },
  ["<Down>"] = { "<Nop>", "Disable down arrow key in Visual mode." },
  ["<Left>"] = { "<Nop>", "Disable left arrow key in Visual mode." },
  ["<Right>"] = { "<Nop>", "Disable right arrow key in Visual mode." },
}

-------------------------------------------------------------------------------
------ INSERT MODE
-------------------------------------------------------------------------------

local insert_mappings = {
  ["<S-Left>"] = { "<Esc>bi", "Move to the previous occuring word." },
  ["<S-Right>"] = { "<Esc><Right>wi", "Move to the next occuring word." },

  -- DISABLE
  ["<Up>"] = { "<Nop>", "Disable up arrow key in Insert mode." },
  ["<Down>"] = { "<Nop>", "Disable down arrow key in Insert mode." },
  ["<Left>"] = { "<Nop>", "Disable left arrow key in Insert mode." },
  ["<Right>"] = { "<Nop>", "Disable right arrow key in Insert mode." },
}

for keys, mapping in pairs(normal_mappings) do
  nmap(keys, mapping[1], mapping[2])
end

for keys, mapping in pairs(cmd_mappings) do
  cmd_map(keys, mapping[1], mapping[2])
end

for keys, mapping in pairs(visual_mappings) do
  xmap(keys, mapping[1], mapping[2])
end

for keys, mapping in pairs(insert_mappings) do
  imap(keys, mapping[1], mapping[2])
end
