{
  den.aspects.maintenance.firmware = {
    nixos = {
      services.fwupd.enable = true;
      hardware.enableRedistributableFirmware = true;
    };

    persist.directories = [
      {
        directory = "/var/lib/fwupd";
        user = "fwupd-refresh";
        group = "fwupd-refresh";
      }
    ];
  };
}
