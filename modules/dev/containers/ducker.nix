{
  den.aspects.dev.ducker.homeManager = { pkgs, ... }: {
    home.packages = [
      pkgs.ducker
      pkgs.dtop
    ];

    xdg.configFile."ducker/config.yaml".source = (pkgs.formats.yaml { }).generate "ducker-config.yaml" {
      theme = {
        use_theme = true;
        title = "#a9b665";
        help = "#e78a4e";
        background = "#282828";
        footer = "#7daea3";
        success = "#a9b665";
        error = "#ea6962";
        positive_highlight = "#d8a657";
        negative_highlight = "#ea6962";
      };
    };
  };
}
