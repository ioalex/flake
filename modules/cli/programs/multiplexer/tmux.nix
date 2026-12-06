{
  den.aspects.cli.tmux.homeManager =
    { config, pkgs, ... }:
    {
      home.packages = [
        pkgs.tmux
        pkgs.tmuxp
      ];

      xdg.configFile = {
        tmux = config.dots.live "modules/cli/programs/multiplexer/_tmux";
        tmuxp = config.dots.live "modules/cli/programs/multiplexer/_tmuxp";
      };
    };
}
