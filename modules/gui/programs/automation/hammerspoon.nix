{
  den.aspects.gui.hammerspoon = {
    provides.to-hosts.darwin.homebrew.casks = [ "hammerspoon" ];

    homeManager =
      { config, ... }:
      {
        xdg.configFile.hammerspoon = config.dots.link {
          path = "modules/gui/programs/automation/_hammerspoon";
        };

        targets.darwin.defaults."org.hammerspoon.Hammerspoon".MJConfigFile =
          "${config.xdg.configHome}/hammerspoon/init.lua";
      };
  };
}
