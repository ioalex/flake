{ den, lib, ... }:
let
  inherit (den.aspects) desktop hardware;
in
{
  den.aspects.profiles.hosts.laptop = {
    includes = [
      hardware.bluetooth
      hardware.upower
      desktop.autoTimezone
    ];

    nixos.services = {
      power-profiles-daemon.enable = true;

      upower = {
        percentageLow = 10;
        percentageCritical = 5;
        percentageAction = 3;
        criticalPowerAction = "PowerOff";
      };
    };

    provides.to-users.homeManager = { pkgs, ... }: {
      programs.noctalia.settings.idle.behavior = {
        lock.timeout = lib.mkForce 300;
        screen-off.timeout = lib.mkForce 330;
        # systemd-ac-power exits 0 on AC, so this only fires on battery
        suspend = {
          enabled = true;
          timeout = 900;
          action = "command";
          command = "${pkgs.systemd}/bin/systemd-ac-power || noctalia msg session lock-and-suspend";
        };
      };
    };

    persist.directories = [ "/var/lib/power-profiles-daemon" ];
  };
}
