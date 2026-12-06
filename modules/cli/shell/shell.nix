{
  den.aspects.cli.shell.homeManager =
    { config, ... }:
    {
      xdg.configFile = {
        shell = config.dots.live "modules/cli/shell/_shell";
        readline = config.dots.live "modules/cli/shell/_readline";
      };
    };
}
