{ den, ... }: {
  den.aspects.gaming.proton = {
    includes = [ (den.batteries.unfree [ "proton-ge-bin" ]) ];

    nixos = { pkgs, ... }: {
      programs.steam = {
        extraCompatPackages = [ pkgs.proton-ge-bin ];
        protontricks.enable = true;
      };

      boot.kernelModules = [ "ntsync" ];

      environment.sessionVariables.MESA_SHADER_CACHE_MAX_SIZE = "8G";

      environment.systemPackages = [ pkgs.protonup-qt ];
    };
  };
}
