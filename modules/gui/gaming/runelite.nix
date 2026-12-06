{
  den.aspects.gaming.runelite = {
    provides.to-users.homeManager =
      { lib, pkgs, ... }:
      {
        home.packages = lib.optionals pkgs.stdenv.hostPlatform.isLinux [ pkgs.runelite ];
      };

    darwin.homebrew.casks = [ "runelite" ];
  };
}
