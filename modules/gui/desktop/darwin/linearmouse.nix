{
  den.aspects.gui.linearmouse = {
    provides.to-hosts.darwin.homebrew.casks = [ "linearmouse" ];

    homeManager =
      { config, ... }:
      {
        xdg.configFile.linearmouse = config.dots.link {
          path = "modules/gui/desktop/darwin/_linearmouse";
        };
      };
  };
}
