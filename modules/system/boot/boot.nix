{
  den.default.nixos.boot.loader = {
    efi.canTouchEfiVariables = true;
    timeout = 0;
    systemd-boot = {
      enable = true;
      consoleMode = "max";
      configurationLimit = 10;
    };
  };
}
