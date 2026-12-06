{
  den.default.nixos.boot.loader = {
    efi.canTouchEfiVariables = true;
    timeout = 0;
    systemd-boot.enable = true;
    systemd-boot.consoleMode = "max";
    systemd-boot.configurationLimit = 10;
  };
}
