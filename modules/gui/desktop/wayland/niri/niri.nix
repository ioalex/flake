{
  den.aspects.gui.niri = {
    homeManager =
      { config, ... }:
      {
        xdg.configFile."niri/config.kdl" =
          config.dots.live "modules/gui/desktop/wayland/niri/_niri/config.kdl";
      };

    provides.to-hosts =
      { user, ... }:
      {
        nixos =
          { pkgs, ... }:
          {
            programs.niri = {
              enable = true;
              useNautilus = false;
            };

            environment.systemPackages = [
              pkgs.xwayland-satellite
              pkgs.ddcutil
            ];
            hardware.i2c.enable = true;
            users.groups.i2c.members = [ user.userName ];

            xdg.sounds.enable = true;
          };
      };
  };
}
