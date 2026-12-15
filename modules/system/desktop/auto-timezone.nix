{
  den.aspects.desktop.autoTimezone = {
    nixos =
      { pkgs, ... }:
      let
        state = "/var/lib/auto-timezone/zone";
      in
      {
        # Zone from geoclue (Wi-Fi lookup via BeaconDB), set through timedated.
        # Needs time.timeZone unset; defaults.locale only sets it with mkDefault.
        services.automatic-timezoned.enable = true;

        # timedated replaces the /etc/localtime symlink, so preservation can't keep it
        # on an ephemeral root (a symlink gets replaced, a bind mount can't be renamed
        # over). Save the zone at shutdown and restore it early at boot, so midas
        # doesn't sit in UTC until geoclue answers. A no-op without impermanence.
        systemd.services.restore-timezone = {
          description = "Restore the last automatic timezone";
          wantedBy = [ "sysinit.target" ];
          after = [ "local-fs.target" ];
          before = [
            "sysinit.target"
            "shutdown.target"
            "automatic-timezoned.service"
          ];
          conflicts = [ "shutdown.target" ];
          unitConfig = {
            DefaultDependencies = false;
            RequiresMountsFor = [ "/var/lib/auto-timezone" ];
          };
          serviceConfig = {
            Type = "oneshot";
            RemainAfterExit = true;
            StateDirectory = "auto-timezone";
          };
          path = [ pkgs.coreutils ];
          script = ''
            [ -s ${state} ] || exit 0
            zone=$(cat ${state})
            if [ -e "/etc/zoneinfo/$zone" ]; then
              ln -sfn "/etc/zoneinfo/$zone" /etc/localtime
            fi
          '';
          preStop = ''
            target=$(readlink /etc/localtime) || exit 0
            case "$target" in
              */zoneinfo/*) printf '%s\n' "''${target##*/zoneinfo/}" >${state} ;;
            esac
          '';
        };
      };

    persist.directories = [ "/var/lib/auto-timezone" ];
  };
}
