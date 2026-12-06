{ den, ... }:
{
  den.aspects.documents.obsidian = {
    includes = [ (den.batteries.unfree [ "obsidian" ]) ];

    homeManager =
      { lib, pkgs, ... }:
      {
        config = lib.mkIf pkgs.stdenv.hostPlatform.isLinux {
          programs.obsidian = {
            enable = true;
            cli.enable = true;

            defaultSettings.app = {
              alwaysUpdateLinks = true;
              spellcheck = true;
            };
          };
        };
      };

    provides.to-hosts.darwin.homebrew.casks = [ "obsidian" ];
  };
}
