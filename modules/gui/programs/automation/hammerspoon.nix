{ inputs, ... }: {
  flake-file.inputs.spoons = {
    url = "github:Hammerspoon/Spoons";
    flake = false;
  };

  den.aspects.gui.hammerspoon = {
    provides.to-hosts.darwin.homebrew.casks = [ "hammerspoon" ];

    homeManager =
      { config, pkgs, ... }:
      let
        spoons = [
          "AutoMuteOnSleep"
          "RecursiveBinder"
          "ReloadConfiguration"
        ];
      in
      {
        xdg.configFile.hammerspoon = config.dots.link {
          path = "modules/gui/programs/automation/_hammerspoon";
        };

        xdg.dataFile."hammerspoon/Spoons".source = pkgs.linkFarm "spoons" (
          map (name: {
            name = "${name}.spoon";
            path = "${inputs.spoons}/Source/${name}.spoon";
          }) spoons
        );

        targets.darwin.defaults."org.hammerspoon.Hammerspoon".MJConfigFile =
          "${config.xdg.configHome}/hammerspoon/init.lua";
      };
  };
}
