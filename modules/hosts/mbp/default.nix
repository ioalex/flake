{
  config,
  den,
  inputs,
  ...
}:
let
  hostname = "mbp";
  username = config.vars.username;
in
{
  den.hosts.${hostname} = {
    system = "aarch64-darwin";
    users.${username} = { };
    syncthingId = "HRKJQJA-NZTRWB7-2FLQAOB-OUMIXHN-7USVXJC-UIK3GXN-ASX6INC-H7YWGAD";
    ageKey = "age1r95scr4sga5sry30jvd2s7tuz7d8fw7390nf8w9qvf2annsqxgxs0y8xc0";

    home-manager.module = inputs.home-manager-darwin.darwinModules.home-manager;
  };

  den.aspects.${hostname} = {
    includes = with den.aspects; [
      profiles.hosts.macosBase
      profiles.hosts.workstation
    ];

    darwin = {
      nixpkgs.source = inputs.nixpkgs-darwin;
      system.stateVersion = 6;

      users.knownUsers = [ username ];
      users.users.${username} = {
        uid = 501;
        home = "/Users/${username}";
      };
    };
  };
}
