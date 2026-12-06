local utils = Prequire("utils")
local create_iabbrevs, create_cabbrevs = utils.create_iabbrevs, utils.create_cabbrevs

local iabbrevs = {
  -- TO-DO COMMENTS
  TODO = [[TODO: (]] .. os.date("%F") .. [[) -]],
  FIX = [[FIX: (]] .. os.date("%F") .. [[) -]],
  HACK = [[HACK: (]] .. os.date("%F") .. [[) -]],
  WARN = [[WARN: (]] .. os.date("%F") .. [[) -]],
  WARNING = [[WARNING: (]] .. os.date("%F") .. [[) -]],
  PERF = [[PERF: (]] .. os.date("%F") .. [[) -]],
  NOTE = [[NOTE: (]] .. os.date("%F") .. [[) -]],

  -- DATE-TIME
  ddt = os.date("%c"),
  yyy = os.date("%Y"),
}

local cabbrevs = {
  ng = "Neogit",
  L = "Lazy",
}

create_iabbrevs(iabbrevs)
create_cabbrevs(cabbrevs)
