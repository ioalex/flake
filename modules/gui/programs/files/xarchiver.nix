{
  den.aspects.gui.xarchiver.homeManager =
    { lib, pkgs, ... }:
    {
      home.packages = lib.optionals pkgs.stdenv.hostPlatform.isLinux [ pkgs.xarchiver ];
    };
}
