{
  config,
  den,
  inputs,
  ...
}:
let
  hostname = "midas";
  username = config.vars.username;
in
{
  den.hosts.${hostname} = {
    system = "x86_64-linux";
    instantiate = inputs.nixpkgs-nixos.lib.nixosSystem;
    users.${username} = { };
    # ageKey = "age1...";
    # syncthingId = "...";

    settings = {
      storage = {
        btrfsLayout = {
          # TODO(midas): the nvme-<model>_<serial> name from `ls -l /dev/disk/by-id` on the installer
          # disk = "/dev/disk/by-id/...";
          # serial = "...";
          ramGiB = 16;
          # hibernating to the btrfs swapfile needs resume_offset, which btrfsLayout doesn't set
          hibernate = false;
        };
        # ephemeral root - state lives in /persist
        impermanence.enable = true;
      };

      hardware = {
        # nixos-hardware covers CPU and GPU
        cpu.vendor = "intel";
        gpu.vendor = "intel";
      };
    };
  };

  den.aspects.${hostname} = {
    includes = with den.aspects; [
      profiles.hosts.workstation
      profiles.hosts.laptop

      storage.btrfsLayout
      storage.btrbk

      hardware.fingerprint
    ];

    nixos = { pkgs, ... }: {
      system.stateVersion = "27.05";
      boot.kernelPackages = pkgs.linuxPackages_zen;
    };
  };
}
