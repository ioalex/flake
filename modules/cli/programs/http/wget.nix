{
  den.aspects.cli.wget.homeManager = { config, pkgs, ... }: {
    home.packages = [ pkgs.wget ];

    xdg.configFile."wget/wgetrc".text = ''
      hsts-file = ${config.home.homeDirectory}/.local/state/wget-hsts
    '';
  };
}
