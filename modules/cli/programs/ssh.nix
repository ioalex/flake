{ config, ... }:
let
  inherit (config) vars;
  sshHost =
    {
      name,
      on ? "tailnet",
      user ? vars.username,
      port ? vars.ssh.port,
    }:
    {
      HostName = "${name}.${if on == "domain" then vars.domain else vars.tailnet}";
      User = user;
      Port = port;
    };
in
{
  den.aspects.cli.ssh.homeManager =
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
        settings = {
          "alex-*" = {
            User = vars.username;
          };
          "atlas alex-atlas" = sshHost { name = "atlas"; };
          "mbp alex-mbp" = sshHost { name = "mbp"; };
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
          }
          // lib.optionalAttrs pkgs.stdenv.hostPlatform.isDarwin {
            UseKeychain = true;
          };
        };
      };

      home.activation.createSshSockets = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
        $DRY_RUN_CMD mkdir -p "${config.home.homeDirectory}/.ssh/sockets"
        $DRY_RUN_CMD chmod 700 "${config.home.homeDirectory}/.ssh/sockets"
      '';
    };
}
