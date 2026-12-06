{
  # gtk4 pipeWire per-app volume mixer
  den.aspects.gui.pwvucontrol.homeManager =
    { lib, pkgs, ... }:
    {
      home.packages = lib.optionals pkgs.stdenv.hostPlatform.isLinux [ pkgs.pwvucontrol ];
    };
}
