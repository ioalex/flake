{
  den.aspects.tuning.memory.nixos = {
    boot.kernel.sysctl = {
      "vm.swappiness" = 180;
      "vm.page-cluster" = 0;
      "vm.dirty_ratio" = 10;
      "vm.dirty_background_ratio" = 5;
      "vm.vfs_cache_pressure" = 50;
    };

    # default oomd is enabled but watches no slices
    systemd.oomd.enable = false;

    services.earlyoom = {
      enable = true;
      freeMemThreshold = 5;
      freeSwapThreshold = 10;
      enableNotifications = true;
      extraArgs = [
        "-g"
        "--avoid"
        "(^|/)(niri|niri-session|noctalia-shell|noctalia|Xwayland|greetd|sshd|systemd|dbus-daemon|dbus-broker|pipewire|wireplumber)$"
        "--prefer"
        "(^|/)(steam|steamwebhelper|gamescope|java|chromium|chrome|firefox|wine|wineserver)$"
      ];
    };
  };
}
