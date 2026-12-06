{ inputs, ... }:
{
  flake-file.inputs.luciole = {
    url = "github:noctalia-dev/luciole/cachix";
    inputs.nixpkgs.autoFollow = false;
  };

  den.aspects.gui.luciole = {
    homeManager =
      { pkgs, ... }:
      {
        imports = [ inputs.luciole.homeModules.default ];
        programs.luciole.enable = true;

        home.packages = with pkgs; [
          ffmpeg
          poppler-utils
        ];
      };

    provides.to-hosts.nixos =
      { lib, pkgs, ... }:
      {
        xdg.portal = {
          extraPortals = [
            inputs.luciole.packages.${pkgs.stdenv.hostPlatform.system}.default
          ];
          config.niri."org.freedesktop.impl.portal.FileChooser" = lib.mkForce [
            "luciole"
            "gtk"
          ];
        };
      };
  };
}
