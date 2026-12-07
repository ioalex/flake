{ config, ... }:
let
  inherit (config) vars;
in
{
  perSystem = { pkgs, ... }: { make-shells.default.packages = [ pkgs.nh ]; };

  den.aspects.cli.nh.homeManager = { config, ... }: {
    programs.nh = {
      enable = true;
      flake = "${config.home.homeDirectory}/${vars.denDir}";
    };
  };
}
