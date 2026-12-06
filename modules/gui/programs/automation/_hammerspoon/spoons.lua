-- luacheck: globals hs

if hs.fs.attributes("Spoons/SpoonInstall.spoon") == nil then
  hs.execute("mkdir -p Spoons; curl -L https://github.com/Hammerspoon/Spoons/raw/master/Spoons/SpoonInstall.spoon.zip | tar xf - -C Spoons/")
end

hs.loadSpoon("SpoonInstall")

local Install = spoon.SpoonInstall

Install.use_syncinstall = true

Install:andUse("ReloadConfiguration", {
  config = {
    watch_paths = { os.getenv("HOME") .. "/.config/hammerspoon" }
  },
  hotkeys = {
    reloadConfiguration = {{"alt"}, "r"}
  },
  start = true,
  fn = function(s)
    hs.alert.show("config loaded")
  end,
})

Install:andUse("EmmyLua")

Install:andUse("AutoMuteOnSleep", {
  start = true,
})

Install:andUse("RecursiveBinder", {
  config = {
    showBindHelper = false,
  },
  fn = function(s)
    local singleKey = s.singleKey

    local keymap = {
        [singleKey("a", "Browser")]     = function() hs.application.launchOrFocus("Zen") end,
        [singleKey("c", "Calendar")]    = function() hs.application.launchOrFocus("Fantastical") end,
        [singleKey("f", "Finder")]      = function() hs.application.launchOrFocus("Finder") end,
        [singleKey("n", "Notes")]       = function() hs.application.launchOrFocus("Obsidian") end,
        [singleKey("o", "Notes")]       = function() hs.application.launchOrFocus("Omnifocus") end,
        [singleKey("p", "Passwords")]       = function() hs.application.launchOrFocus("KeePassXC") end,
        [singleKey("Return", "Terminal")]    = function() hs.application.launchOrFocus("Ghostty") end,
    }

    hs.hotkey.bind({"alt"}, "A", s.recursiveBind(keymap))
  end,
})
