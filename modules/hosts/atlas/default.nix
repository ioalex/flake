{
  config,
  den,
  inputs,
  ...
}:
let
  hostname = "atlas";
  username = config.vars.username;
in
{
  den.hosts.${hostname} = {
    system = "x86_64-linux";
    instantiate = inputs.nixpkgs-nixos.lib.nixosSystem;
    users.${username} = { };
    syncthingId = "BA35ZP7-5S7DF55-VC47VKH-6LV5JWE-A6EMI3W-OTRMLXH-E6LKEWX-T3DJQAG";
    ageKey = "age1w0utyqtacc4hca2vj5e4zhlfhj59w96a7dwk8pth5w5mpz0heefsuwr63t";

    settings = {
      storage = {
        btrfsLayout = {
          disk = "/dev/disk/by-id/nvme-Samsung_SSD_9100_PRO_with_Heatsink_2TB_S7ZNNJ0Y800937X";
          serial = "S7ZNNJ0Y800937X";
          protectedSerials = [ "S7YFNJ0YB08170V" ];
          ramGiB = 64;
          hibernate = false;
        };
        # ephemeral root - state lives in /persist
        impermanence.enable = true;
      };

      networking = {
        ssh.interfaces = [
          "wlp11s0"
          "eno1"
        ];
        avahi.interface = "eno1";
      };

      hardware = {
        cpu.vendor = "amd";
        gpu.vendor = "amd";
      };
    };
  };

  den.aspects.${hostname} = {
    includes = with den.aspects; [
      profiles.hosts.workstation
      profiles.hosts.server
      profiles.hosts.gaming

      storage.btrfsLayout
      storage.btrbk

      networking.tailscaleExitNode

      boot.secureBoot

      hardware.bluetooth
      hardware.upower

      tuning.performance
      tuning.ananicy
    ];

    nixos = { pkgs, ... }: {
      system.stateVersion = "27.05";
      boot.kernelPackages = pkgs.linuxPackages_zen;
    };
  };
}
