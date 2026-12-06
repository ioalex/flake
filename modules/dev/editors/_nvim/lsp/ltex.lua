--- read_files: read an external file and insert lines into a table
---@param files table
---@return table
local function read_files(files)
  local dict = {}
  for _, file in ipairs(files) do
    local f = io.open(file, "r")
    if f == nil then
      ---@diagnostic disable-next-line: missing-return-value
      return
    else
      for l in f:lines() do
        table.insert(dict, l)
      end
    end
  end
  return dict
end

local dictionary_file = {
  ["en-AU"] = { Config.spellfile },
}

---@type vim.lsp.Config
return {
  settings = {
    ltex = {
      enabled = {
        "bibtex",
        "context",
        "context.tex",
        "latex",
        "markdown",
        "org",
        "restructuredtext",
        "rsweave",
      },
      language = "en-AU",
      dictionary = {
        ["en-AU"] = read_files(dictionary_file["en-AU"] or {}),
      },
      disabledRules = {},
      enabledRules = {},
      additionalRules = {
        enablePickyRules = false,
        motherTongue = "en-AU",
      },
    },
  },
}
