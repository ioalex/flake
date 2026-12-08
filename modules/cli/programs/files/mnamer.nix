{
  den.aspects.cli.mnamer.homeManager = { pkgs, ... }: {
    # renames movie and tv files using tmdb/tvdb metadata
    home.packages = [ pkgs.mnamer ];
  };
}
