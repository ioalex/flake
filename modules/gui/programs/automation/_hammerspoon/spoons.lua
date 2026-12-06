-- luacheck: globals hs spoon

package.path = package.path
    .. ";" .. os.getenv("HOME") .. "/.local/share/hammerspoon/Spoons/?.spoon/init.lua"

hs.loadSpoon("ReloadConfiguration")
spoon.ReloadConfiguration.watch_paths = { os.getenv("HOME") .. "/.config/hammerspoon" }
spoon.ReloadConfiguration:bindHotkeys({
  reloadConfiguration = { { "alt" }, "r" },
})
spoon.ReloadConfiguration:start()
hs.alert.show("config loaded")

hs.loadSpoon("AutoMuteOnSleep")
spoon.AutoMuteOnSleep:start()

hs.loadSpoon("RecursiveBinder")
spoon.RecursiveBinder.showBindHelper = false

local singleKey = spoon.RecursiveBinder.singleKey

local keymap = {
  [singleKey("a", "Browser")]       = function() hs.application.launchOrFocus("Zen") end,
  [singleKey("c", "Calendar")]      = function() hs.application.launchOrFocus("Fantastical") end,
  [singleKey("f", "Finder")]        = function() hs.application.launchOrFocus("Finder") end,
  [singleKey("n", "Notes")]         = function() hs.application.launchOrFocus("Obsidian") end,
  [singleKey("o", "Notes")]         = function() hs.application.launchOrFocus("Omnifocus") end,
  [singleKey("p", "Passwords")]     = function() hs.application.launchOrFocus("KeePassXC") end,
  [singleKey("Return", "Terminal")] = function() hs.application.launchOrFocus("Ghostty") end,
}

hs.hotkey.bind({ "alt" }, "A", spoon.RecursiveBinder.recursiveBind(keymap))
