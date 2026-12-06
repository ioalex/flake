-- vim: ft=lua tw=80

-- Rerun tests only if their modification time changed.
cache = true
allow_defined = true

ignore = {
  "122", -- Indirectly setting a readonly global.
  "142", -- Setting an undefined field of a global variable.
  "143", -- Accessing an undefined field of a global variable.
  "212", -- Unused argument
}

-- Global objects defined by the C code
read_globals = {
  "vim",
}

globals = {
  "Prequire",
  "Paths",
  "Config",
  "Snacks",
}
