{ inputs, ... }:
{
  den.aspects.cli.cava.homeManager =
    { lib, pkgs, ... }:
    let
      isDarwin = pkgs.stdenv.hostPlatform.isDarwin;
      isLinux = pkgs.stdenv.hostPlatform.isLinux;
    in
    {
      programs.cava = {
        enable = true;
        package = lib.mkIf isDarwin inputs.nixpkgs.legacyPackages.${pkgs.stdenv.hostPlatform.system}.cava;
        settings = {
          general.sleep_timer = 3;
          smoothing.monstercat = 1;
          color = {
            gradient = 1;
            gradient_color_1 = "'#98971a'";
            gradient_color_2 = "'#d79921'";
            gradient_color_3 = "'#d65d0e'";
            gradient_color_4 = "'#cc241d'";
          };
        }
        // lib.optionalAttrs isDarwin {
          input = {
            method = "coreaudio";
            source = "tap";
          };
        }
        // lib.optionalAttrs isLinux {
          input = {
            method = "pipewire";
            source = "auto";
          };
        };
      };
    };
}
