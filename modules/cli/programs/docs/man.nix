{
  # Cache the man index so apropos / `man -k` work. Home Manager has no man
  # package on darwin (macOS's own man is used), and caching there is a no-op
  # that only produces a warning, so only cache where HM ships man-db.
  den.aspects.cli.man.homeManager =
    { config, ... }:
    {
      programs.man.generateCaches = config.programs.man.package != null;
    };
}
