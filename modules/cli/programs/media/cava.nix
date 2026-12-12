{ inputs, ... }: {
  den.aspects.cli.cava = {
    homeManager.programs.cava = {
      enable = true;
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
      };
    };

    homeDarwin = { pkgs, ... }: {
      programs.cava = {
        package = inputs.nixpkgs.legacyPackages.${pkgs.stdenv.hostPlatform.system}.cava;
        settings.input = {
          method = "coreaudio";
          source = "tap";
        };
      };
    };

    homeLinux.programs.cava.settings.input = {
      method = "pipewire";
      source = "auto";
    };
  };
}
