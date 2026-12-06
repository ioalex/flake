{
  den.aspects.maintenance.firmware.nixos = {
    services.fwupd.enable = true;
    preservation.preserveAt."/persist".directories = [
      {
        directory = "/var/lib/fwupd";
        user = "fwupd-refresh";
        group = "fwupd-refresh";
      }
    ];
    hardware.enableRedistributableFirmware = true;
  };
}
