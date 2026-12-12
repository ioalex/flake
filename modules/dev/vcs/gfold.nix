{
  den.aspects.dev.gfold.homeManager = { config, pkgs, ... }: {
    home.packages = [ pkgs.gfold ];

    xdg.configFile."gfold/config.toml".source = (pkgs.formats.toml { }).generate "gfold-config.toml" {
      paths = [
        config.dots.dirs.projects
        config.dots.dirs.sync
        config.dots.root
        "${config.xdg.configHome}"
      ];
      display_mode = "Classic";
      color_mode = "Always";
    };
  };
}
