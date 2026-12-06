{ den, config, ... }:
let
  inherit (den.aspects) profiles services;
  inherit (config) vars;
  username = vars.username;
in
{
  den.aspects.${username} = {
    includes = [
      den.batteries.primary-user

      profiles.users.cli
      profiles.users.dev
      profiles.users.gui

      services.syncthing
    ];

    user.openssh.authorizedKeys.keys = [
      (builtins.readFile ./id_ed25519.pub)
    ];

    homeManager.programs.git = {
      settings = {
        user = {
          name = vars.fullName;
          email = vars.email;
        };
        github.user = "ioalex";
      };
      signing = {
        key = vars.signingKey;
        format = "openpgp";
        signByDefault = true;
      };
    };
  };
}
