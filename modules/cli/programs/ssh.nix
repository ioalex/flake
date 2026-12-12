{ config, lib, ... }:
let
  inherit (config) vars;
  # One Host entry per host that opts in (settings.cli.ssh.enable, default true).
  hostEntries = lib.concatMapAttrs (
    name: h:
    let
      cfg = h.settings.cli.ssh;
    in
    lib.optionalAttrs cfg.enable {
      "${name} ${vars.username}-${name}" =
        sshHost (
          {
            inherit name;
          }
          // lib.optionalAttrs (cfg.user != null) { inherit (cfg) user; }
          // lib.optionalAttrs (cfg.port != null) { inherit (cfg) port; }
        )
        // lib.optionalAttrs (cfg.hostName != null) { HostName = cfg.hostName; };
    }
  ) config.fleet.hosts;
  sshHost =
    {
      name,
      on ? "tailnet",
      port ? vars.ssh.port,
      user ? vars.username,
    }:
    {
      HostName = "${name}.${if on == "domain" then vars.domain else vars.tailnet}";
      User = user;
      Port = port;
    };
in
{
  den.aspects.cli.ssh = {
    settings = {
      enable = lib.mkOption {
        type = lib.types.bool;
        default = true;
        description = "Generate an ssh client Host entry for this host.";
      };

      hostName = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        default = null;
        example = "192.168.1.20";
        description = "Override HostName (default: <name>.<tailnet>).";
      };

      user = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        default = null;
        description = "Override User (default: vars.username).";
      };

      port = lib.mkOption {
        type = lib.types.nullOr lib.types.port;
        default = null;
        description = "Override Port (default: vars.ssh.port).";
      };
    };

    homeManager =
      {
        config,
        lib,
        pkgs,
        ...
      }:
      {
        home.packages = [ pkgs.sshs ];

        programs.ssh = {
          enable = true;
          enableDefaultConfig = false;
          includes = [ "${config.home.homeDirectory}/.ssh/config.local" ];
          settings = hostEntries // {
            "alex-*" = {
              User = vars.username;
            };
            forge = sshHost {
              name = "git";
              on = "domain";
              user = "git";
              port = 222;
            };
            "github.com gitlab.com git.sr.ht" = {
              User = "git";
            };
            "*" = {
              HostKeyAlgorithms = [
                "ssh-ed25519"
                "ecdsa-sha2-nistp256"
                "rsa-sha2-512"
              ];
              PubkeyAcceptedAlgorithms = [
                "ssh-ed25519"
                "ecdsa-sha2-nistp256"
                "rsa-sha2-512"
              ];
              AddKeysToAgent = "yes";
              IdentitiesOnly = true;
              IdentityFile = "${config.home.homeDirectory}/.ssh/id_ed25519";
              ControlMaster = "auto";
              ControlPath = "${config.home.homeDirectory}/.ssh/sockets/%r@%h-%p";
              ControlPersist = "10m";
              ServerAliveInterval = 60;
              ServerAliveCountMax = 3;
              ConnectTimeout = 10;
              HashKnownHosts = true;
              VisualHostKey = true;
              ForwardAgent = false;
              ForwardX11 = false;
              StrictHostKeyChecking = "ask";
              Compression = false;
            };
          };
        };

        home.activation.createSshSockets = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
          $DRY_RUN_CMD mkdir -p "${config.home.homeDirectory}/.ssh/sockets"
          $DRY_RUN_CMD chmod 700 "${config.home.homeDirectory}/.ssh/sockets"
        '';
      };

    homeDarwin.programs.ssh.settings."*".UseKeychain = true;
  };
}
