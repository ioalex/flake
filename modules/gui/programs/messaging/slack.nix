{ den, ... }: {
  den.aspects.messaging.slack = {
    includes = [ (den.batteries.unfree [ "slack" ]) ];

    homeLinux = { pkgs, ... }: { home.packages = [ pkgs.slack ]; };

    brew.casks = [ "slack" ];
  };
}
