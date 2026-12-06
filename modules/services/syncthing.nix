{ lib, config, ... }:
let
  allDevices = lib.mapAttrs (_: host: { id = host.syncthingId; }) (
    lib.filterAttrs (_: host: host.syncthingId != null) (
      lib.concatMapAttrs (_system: hosts: hosts) config.den.hosts
    )
  );
in
{
  den.aspects.services.syncthing = {
    includes = [
      (
        { host, ... }:
        let
          peers = lib.filter (name: name != host.hostName) (lib.attrNames allDevices);
        in
        {
          homeManager =
            { config, ... }:
            {
              services.syncthing = {
                enable = true;
                overrideDevices = true;
                overrideFolders = true;
                settings = {
                  devices = lib.getAttrs peers allDevices;
                  folders.sync = {
                    id = "sync";
                    label = "Sync";
                    path = "${config.home.homeDirectory}/Sync";
                    devices = peers;
                  };
                  options = {
                    urAccepted = -1;
                    localAnnounceEnabled = true;
                    relaysEnabled = true;
                  };
                };
              };
            };
        }
      )
    ];

    provides.to-hosts.nixos.networking.firewall = {
      allowedTCPPorts = [ 22000 ];
      allowedUDPPorts = [
        22000
        21027
      ];
    };
  };
}
