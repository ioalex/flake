{ den, ... }:
{
  den.aspects.messaging.slack = {
    includes = [ (den.batteries.unfree [ "slack" ]) ];

    homeManager =
      { lib, pkgs, ... }:
      {
        config = lib.mkIf pkgs.stdenv.hostPlatform.isLinux {
          home.packages = [ pkgs.slack ];
        };
      };

    provides.to-hosts.darwin.homebrew.casks = [ "slack" ];
  };
}
