{ lib, ... }: {
  den.aspects.storage.btrbk.includes = [
    (
      { host, ... }:
      let
        impermanent = host.settings.storage.impermanence.enable;
        stateDir = if impermanent then "persist" else "root";
      in
      lib.optionalAttrs (host.class == "nixos") {
        nixos = {
          systemd.tmpfiles.rules = [
            "d /.snapshots/home 0755 root root -"
            "d /.snapshots/srv 0755 root root -"
            "d /.snapshots/${stateDir} 0755 root root -"
          ];

          services.btrbk.instances.local = {
            onCalendar = "hourly";
            snapshotOnly = true;
            settings = {
              timestamp_format = "long";
              snapshot_create = "onchange";
              volume."/" = {
                subvolume = {
                  home = {
                    snapshot_dir = ".snapshots/home";
                    snapshot_preserve_min = "2d";
                    snapshot_preserve = "48h 14d 8w 6m";
                  };
                  srv = {
                    snapshot_dir = ".snapshots/srv";
                    snapshot_preserve_min = "1d";
                    snapshot_preserve = "14d 8w 4m";
                  };
                }
                // (
                  if impermanent then
                    {
                      persist = {
                        snapshot_dir = ".snapshots/persist";
                        snapshot_preserve_min = "latest";
                        snapshot_preserve = "7d 4w 3m";
                      };
                    }
                  else
                    {
                      "." = {
                        snapshot_name = "root";
                        snapshot_dir = ".snapshots/root";
                        snapshot_preserve_min = "1d";
                        snapshot_preserve = "7d 4w 2m";
                      };
                    }
                );
              };
            };
          };
        };
      }
    )
  ];
}
