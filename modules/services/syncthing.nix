{ config, lib, ... }:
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
            {
              config,
              lib,
              pkgs,
              ...
            }:
            let
              certPath = config.sops.secrets.${secretName "cert"}.path;
              keyPath = config.sops.secrets.${secretName "key"}.path;
              secretName = kind: "syncthing-${kind}";
              secretsFile = ../../secrets/syncthing/${host.name}.yaml;
              secretsReady = builtins.pathExists secretsFile;
              waitForKeys = pkgs.writeShellScript "syncthing-wait-for-sops-keys" ''
                for _ in $(${lib.getExe' pkgs.coreutils "seq"} 60); do
                  if [ -r ${lib.escapeShellArg certPath} ] && [ -r ${lib.escapeShellArg keyPath} ]; then
                    exec "$@"
                  fi
                  ${lib.getExe' pkgs.coreutils "sleep"} 1
                done
                echo "syncthing: sops-nix did not provide the cert and key within 60s" >&2
                exit 1
              '';
            in
            lib.mkMerge [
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
              }

              (lib.mkIf secretsReady {
                sops.secrets = lib.genAttrs [ (secretName "cert") (secretName "key") ] (name: {
                  sopsFile = secretsFile;
                  # YAML keys in the per-host file are just "cert" and "key".
                  key = lib.removePrefix "syncthing-" name;
                  mode = "0400";
                });
                services.syncthing = {
                  cert = certPath;
                  key = keyPath;
                };
              })

              (lib.mkIf (secretsReady && pkgs.stdenv.hostPlatform.isLinux) {
                systemd.user.services.syncthing.Unit = {
                  After = [ "sops-nix.service" ];
                  Wants = [ "sops-nix.service" ];
                  Requires = [ "sops-nix.service" ];
                };
              })

              (lib.mkIf (secretsReady && pkgs.stdenv.hostPlatform.isDarwin) {
                launchd.agents.syncthing.config.ProgramArguments = lib.mkBefore [ "${waitForKeys}" ];
              })
            ];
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
