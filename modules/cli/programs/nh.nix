{ config, ... }:
let
  inherit (config) vars;
in
{
  den.aspects.cli.nh.homeManager =
    { config, ... }:
    {
      programs.nh = {
        enable = true;
        flake = "${config.home.homeDirectory}/${vars.denDir}";
      };
    };
}
