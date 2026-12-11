{
  den.aspects.atlas.nixos = { lib, modulesPath, ... }: {
    imports = [ (modulesPath + "/installer/scan/not-detected.nix") ];

    boot = {
      initrd.availableKernelModules = [
        "nvme"
        "xhci_pci"
        "ahci"
        "usbhid"
        "usb_storage"
        "sd_mod"
      ];

      # load the MT7925 Wi-Fi driver early; udev otherwise binds it ~20s after
      # boot, so the network isn't up by the time Noctalia starts
      kernelModules = [ "mt7925e" ];

      # keep flaky USB devices from holding up boot
      kernelParams = [
        # give up on a stuck udev event in the initrd after 10s
        "rd.udev.event_timeout=10"
        # wait 1s per USB descriptor read instead of 5s so failed attempts retry sooner
        "usbcore.initial_descriptor_timeout=1000"
      ];
    };

    hardware.enableRedistributableFirmware = lib.mkDefault true;
  };
}
