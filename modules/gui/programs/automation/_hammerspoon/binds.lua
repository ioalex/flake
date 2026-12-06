-- luacheck: globals hs

local function bind_launcher(modifier, key, app)
	hs.hotkey.bind(modifier, key, function()
	hs.application.launchOrFocus(app)
	end)
end

bind_launcher({"alt"}, "Return", "Ghostty")
-- bind_launcher({"alt"}, "A", "Zen")
bind_launcher({"cmd", "shift"}, "X", "KeePassXC")

hs.hotkey.bind(hyper, ",", function()
  local url =
    "x-apple.systempreferences:com.apple.Software-Update-Settings.extension"
  local scheme = url:match("^([^:]+)")
  local handler = hs.urlevent.getDefaultHandler(scheme)
  hs.urlevent.openURLWithBundle(url, handler)
end)

hs.hotkey.bind({"ctrl", "alt"}, "C", function()
    local win = hs.window.focusedWindow()
    if win then
        win:centerOnScreen(nil, true)
    end
end)
