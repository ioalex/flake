{
  den.aspects.dev.gfold.homeManager = { config, pkgs, ... }: {
    home.packages = [ pkgs.gfold ];

    xdg.configFile."gfold/config.toml".source = (pkgs.formats.toml { }).generate "gfold-config.toml" {
      paths = [
        "${config.home.homeDirectory}/Projects"
        "${config.home.homeDirectory}/Sync"
        "${config.xdg.configHome}"
      ];
      display_mode = "Classic";
      color_mode = "Always";
    };
  };
}
