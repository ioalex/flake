{ den, ... }: {
  den.aspects.gaming.steam = {
    includes = [
      (den.batteries.unfree [
        "steam"
        "steam-unwrapped"
        "steamcmd"
      ])
    ];

    nixos = { pkgs, ... }: {
      programs.steam = {
        enable = true;
        remotePlay.openFirewall = true;
        localNetworkGameTransfers.openFirewall = true;
      };
      environment.systemPackages = [ pkgs.steamcmd ];
    };

    darwin.homebrew.casks = [
      "steam"
      "steamcmd"
    ];
  };
}
