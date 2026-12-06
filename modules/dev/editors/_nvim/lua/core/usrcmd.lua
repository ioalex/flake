local cmd = vim.cmd
local user_command = Prequire("utils").command
local misc = Prequire("utils.misc")

user_command("Format", function()
  vim.lsp.buf.format({ async = true })
end, { desc = "Format file using LSP." })

user_command("FormatDisable", function(args)
  if args.bang then
    -- FormatDisable! will disable formatting just for this buffer
    vim.b.disable_autoformat = true
  else
    vim.g.disable_autoformat = true
  end
end, {
  desc = "Disable autoformat-on-save",
  bang = true,
})

user_command("FormatEnable", function()
  vim.b.disable_autoformat = false
  vim.g.disable_autoformat = false
end, {
  desc = "Re-enable autoformat-on-save",
})

user_command("OpenURIUnderCursor", misc.open_uri_under_cursor, { desc = "Open the URI under the cursor." })

user_command("Tokei", function()
  cmd("!tokei")
end, { desc = "Display code statistics." })

user_command("LOC", function()
  cmd("!tokei -f %")
end, { desc = "Display total lines of code for the current buffer." })

user_command("ToggleRelativeNumber", misc.toggle_rel_number, { force = true, desc = "Toggle relative number." })

user_command("SudoWrite", function()
  cmd("write !sudo -A tee > /dev/null % edit")
end, { bang = true, nargs = 0, desc = "Sudo Write." })

user_command("Dot", misc.source_dotenv, { desc = "Source dotenv file." })
