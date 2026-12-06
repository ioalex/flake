---@module "lazy"
---@type LazySpec
return {
  {
    "p00f/clangd_extensions.nvim",
    url = "https://git.sr.ht/~p00f/clangd_extensions.nvim",
    ft = { "c", "cpp" },
    opts = {
      server = {
        capabilities = {
          textDocument = {
            completion = {
              editsNearCursor = true,
            },
          },
          offsetEncoding = "utf-16",
        },
      },
    },
  },
}
