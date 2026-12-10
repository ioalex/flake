{
  # gtk4 pipeWire per-app volume mixer
  den.aspects.gui.pwvucontrol.homeLinux = { pkgs, ... }: { home.packages = [ pkgs.pwvucontrol ]; };
}
