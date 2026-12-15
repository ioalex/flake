{ inputs, ... }: {
  flake-file.inputs.nixos-hardware = {
    url = "github:NixOS/nixos-hardware";
    inputs.nixpkgs.follows = "nixpkgs";
  };

  den.aspects.midas.nixos = { lib, modulesPath, ... }: {
    imports = [
      (modulesPath + "/installer/scan/not-detected.nix")
      inputs.nixos-hardware.nixosModules.lenovo-thinkpad-x1-6th-gen
    ];

    # TODO(midas): check against `nixos-generate-config --show-hardware-config` on the installer
    boot = {
      initrd.availableKernelModules = [
        "xhci_pci"
        "nvme"
        "usb_storage"
        "sd_mod"
        "rtsx_pci_sdmmc"
      ];
      kernelModules = [ "kvm-intel" ];
    };

    # ThinkPad charge thresholds (thinkpad_acpi): start charging below 75%, stop at 80%.
    services.udev.extraRules = ''
      ACTION=="add", SUBSYSTEM=="power_supply", KERNEL=="BAT0", ATTR{charge_control_start_threshold}="75", ATTR{charge_control_end_threshold}="80"
    '';

    hardware.enableRedistributableFirmware = lib.mkDefault true;
  };
}
