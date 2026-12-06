{ den, lib, ... }:
{
  den.aspects.virtualisation.docker = {
    nixos = {
      virtualisation.docker = {
        enable = true;
        enableOnBoot = true;

        autoPrune = {
          enable = true;
          dates = "weekly";
          # flags = [ "--all" ];
        };

        daemon.settings = {
          # containers survive daemon restarts on switch
          live-restore = true;
          log-driver = "json-file";
          log-opts = {
            max-size = "10m";
            max-file = "3";
          };
        };
      };
    };

    includes = [
      den.aspects.virtualisation.dockerFirewall

      (
        { host, ... }:
        lib.optionalAttrs (host.class == "nixos") {
          nixos.users.groups.docker.members = map (u: u.userName) (lib.attrValues host.users);
        }
      )
    ];
  };
}
