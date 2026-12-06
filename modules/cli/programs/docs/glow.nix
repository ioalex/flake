{
  den.aspects.cli.glow.homeManager = { pkgs, ... }: {
    home.packages = [ pkgs.glow ];

    xdg.configFile."glow/glow.yml".source = (pkgs.formats.yaml { }).generate "glow-config.yaml" {
      style = "auto";
      mouse = false;
      pager = true;
      width = 120;
      all = false;
    };
  };
}
