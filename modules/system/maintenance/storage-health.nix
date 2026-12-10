{
  den.aspects.maintenance.storageHealth = {
    nixos = { pkgs, ... }: {
      services = {
        fstrim.enable = true;

        btrfs.autoScrub = {
          enable = true;
          interval = "monthly";
          fileSystems = [ "/" ];
        };

        smartd = {
          enable = true;
          notifications = {
            systembus-notify.enable = true;
            wall.enable = true;
          };
        };
      };

      systemd.services = {
        "btrfs-scrub@".onFailure = [ "btrfs-scrub-notify.service" ];
        btrfs-scrub-notify = {
          description = "Notify that a btrfs scrub failed";
          serviceConfig = {
            Type = "oneshot";
            ExecStart = pkgs.writeShellScript "btrfs-scrub-notify" ''
              ${pkgs.util-linux}/bin/wall "btrfs scrub failed"
              ${pkgs.dbus}/bin/dbus-send --system \
                / net.nuetzlich.SystemNotifications.Notify \
                "string:btrfs scrub failed" \
                "string:Check journalctl -u btrfs-scrub@-.service"
            '';
          };
        };
      };
    };

    # scrub status and SMART attribute history across boots
    persist.directories = [
      "/var/lib/btrfs"
      "/var/lib/smartmontools"
    ];
  };
}
