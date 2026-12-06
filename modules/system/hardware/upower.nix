{
  den.aspects.hardware.upower.nixos = {
    services.upower.enable = true;
    preservation.preserveAt."/persist".directories = [ "/var/lib/upower" ];
  };
}
