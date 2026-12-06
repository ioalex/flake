{
  den.aspects.dev.emacs.homeManager =
    { config, pkgs, ... }:
    {
      programs.emacs = {
        enable = true;
        package = pkgs.emacs-nox;
      };
      services.emacs.enable = false;

      xdg.configFile.emacs = config.dots.live "modules/dev/editors/_emacs";
    };
}
