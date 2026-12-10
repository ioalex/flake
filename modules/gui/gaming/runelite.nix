{
  den.aspects.gaming.runelite = {
    provides.to-users.homeLinux = { pkgs, ... }: { home.packages = [ pkgs.runelite ]; };

    brew.casks = [ "runelite" ];
  };
}
