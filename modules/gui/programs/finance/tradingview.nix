{ den, ... }: {
  den.aspects.finance.tradingview = {
    includes = [ (den.batteries.unfree [ "tradingview" ]) ];

    homeLinux = { pkgs, ... }: { home.packages = [ pkgs.tradingview ]; };

    brew.casks = [ "tradingview" ];
  };
}
