{
  perSystem = { pkgs, ... }: { make-shells.default.packages = [ pkgs.nh ]; };

  den.aspects.cli.nh.homeManager = { config, ... }: {
    programs.nh = {
      enable = true;
      flake = config.dots.root;
    };
  };
}
