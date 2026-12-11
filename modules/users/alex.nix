{ config, den, ... }:
let
  inherit (den.aspects) profiles services;
  inherit (config) vars;
  inherit (vars) username;
in
{
  den.users.${username} = {
    ageKey = "age12kxzz6y0e8tagmc7ulumrf64ag4zq8938krnqddl9rg6fdcuef3qvlkw6m";
    inherit (vars)
      email
      fullName
      githubUsername
      signingKey
      ;
  };

  den.aspects.${username} = {
    includes = [
      den.batteries.primary-user

      profiles.users.cli
      profiles.users.dev
      profiles.users.gui

      services.syncthing
    ];

    user.openssh.authorizedKeys.keys = [ (builtins.readFile ./id_ed25519.pub) ];

    homeManager = { user, ... }: {
      programs.git = {
        settings = {
          user = {
            name = user.fullName;
            inherit (user) email;
          };
          github.user = user.githubUsername;
        };
        signing = {
          key = user.signingKey;
          format = "openpgp";
          signByDefault = true;
        };
      };
    };
  };
}
