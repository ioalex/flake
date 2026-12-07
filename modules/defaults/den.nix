{
  config,
  den,
  lib,
  ...
}:
let
  inherit (den.aspects) profiles;
in
{
  den = {
    migrations.user-host-content.acknowledged = true;

    schema = {
      host.includes = [
        den.batteries.hostname
        den.batteries.mutual-provider
        profiles.hosts.base
      ];

      user = {
        classes = lib.mkDefault [
          "user"
          "homeManager"
        ];

        includes = [
          den.batteries.define-user
          profiles.users.base
        ];
      };
    };

    default = {
      includes = [ den.batteries.inputs' ];

      nixos.system.stateVersion = lib.mkDefault config.vars.stateVersion;
      homeManager.home.stateVersion = lib.mkDefault config.vars.stateVersion;
    };
  };
}
