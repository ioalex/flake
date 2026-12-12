{
  den.aspects.dev.ghq.homeManager = { config, pkgs, ... }: {
    home.packages = [ pkgs.ghq ];

    programs.git.settings.ghq.root = "${config.dots.dirs.projects}/ghq";
  };
}
