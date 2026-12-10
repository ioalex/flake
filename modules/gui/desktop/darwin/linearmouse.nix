{
  den.aspects.gui.linearmouse = {
    brew.casks = [ "linearmouse" ];

    homeManager = { config, ... }: {
      xdg.configFile.linearmouse = config.dots.link { path = "modules/gui/desktop/darwin/_linearmouse"; };
    };
  };
}
