# starts the /srv/docker/server compose stack at boot and takes it down at shutdown.
_: {
  den.aspects.atlas.nixos =
    { config, ... }:
    let
      dir = "/srv/docker/server";
      docker = "${config.virtualisation.docker.package}/bin/docker";
    in
    {
      systemd.services.compose-server = {
        description = "Docker Compose stack in ${dir}";
        wantedBy = [ "multi-user.target" ];
        requires = [ "docker.service" ];
        wants = [ "network-online.target" ];
        after = [
          "docker.service"
          "network-online.target"
        ];
        unitConfig.RequiresMountsFor = [ dir ];
        # a switch shouldn't bounce the whole stack
        restartIfChanged = false;
        serviceConfig = {
          Type = "oneshot";
          RemainAfterExit = true; # keeps it active so ExecStop runs at shutdown
          WorkingDirectory = dir;
          ExecStart = "${docker} compose up -d --remove-orphans";
          ExecStop = "${docker} compose down";
          TimeoutStartSec = "10min";
          TimeoutStopSec = "5min";
        };
      };
    };
}
