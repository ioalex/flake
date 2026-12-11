{ config, ... }:
let
  inherit (config) vars;
in
{
  den.aspects.networking.ssh = {
    nixos =
      {
        config,
        host,
        lib,
        ...
      }:
      {
        options.networking.sshInterfaces = lib.mkOption {
          type = lib.types.listOf lib.types.str;
          default = [ ];
          description = "Fallback interfaces where sshd port is opened.";
          example = [ "wlp11s0" ];
        };

        config = {
          services.openssh = {
            enable = true;
            openFirewall = false;
            ports = [ vars.ssh.port ];
            hostKeys = [
              {
                type = "ed25519";
                path = "/etc/ssh/ssh_host_ed25519_key";
              }
            ];
            settings = {
              PasswordAuthentication = false;
              KbdInteractiveAuthentication = false;
              PermitRootLogin = "no";
              AllowUsers = map (u: u.userName) (lib.attrValues host.users);
              X11Forwarding = false;
              AllowAgentForwarding = false;
              MaxAuthTries = 3;
              ClientAliveInterval = 60;
              ClientAliveCountMax = 3;
            };
          };

          networking.firewall.interfaces =
            lib.genAttrs ([ "tailscale0" ] ++ config.networking.sshInterfaces)
              (_: {
                allowedTCPPorts = [ vars.ssh.port ];
              });
        };
      };

    persist = { config, lib, ... }: {
      files = lib.concatMap (
        key:
        map
          (file: {
            inherit file;
            how = "symlink";
            configureParent = true;
          })
          [
            key.path
            "${key.path}.pub"
          ]
      ) config.services.openssh.hostKeys;
    };
  };
}
