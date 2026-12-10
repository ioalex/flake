{
  den.aspects.hardware.upower = {
    nixos.services.upower.enable = true;
    persist.directories = [ "/var/lib/upower" ];
  };
}
