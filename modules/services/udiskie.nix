{
  den.aspects.services.udiskie = {
    homeManager =
      { lib, pkgs, ... }:
      lib.mkIf pkgs.stdenv.hostPlatform.isLinux {
        services.udiskie = {
          enable = true;
          automount = true;
          notify = true;
          tray = "never";
        };
      };
  };
}
