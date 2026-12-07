{ den, ... }:
let
  inherit (den.aspects)
    defaults
    maintenance
    networking
    security
    tuning
    ;
in
{
  den.aspects.profiles.hosts.base = {
    includes = [
      defaults.nix
      defaults.nixpkgs
      defaults.locale
      defaults.trustedUsers

      security.sudo
      security.pam
      security.hardening
      security.sops
      security.sopsPasswords

      networking.firewall
      networking.ssh
      networking.tailscale
      networking.avahi
      networking.hosts

      tuning.zram
      tuning.memory
      tuning.inotify

      maintenance.firmware
      maintenance.storageHealth
      maintenance.journald
      maintenance.fastNixGc
    ];

    nixos = { lib, pkgs, ... }: {
      programs.git.enable = true;
      boot.kernelPackages = lib.mkDefault pkgs.linuxPackages_latest;
    };
  };
}
