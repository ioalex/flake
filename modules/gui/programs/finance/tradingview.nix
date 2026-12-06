{ den, ... }:
{
  den.aspects.finance.tradingview = {
    includes = [ (den.batteries.unfree [ "tradingview" ]) ];

    homeManager =
      { lib, pkgs, ... }:
      {
        home.packages = lib.optionals pkgs.stdenv.hostPlatform.isLinux [ pkgs.tradingview ];
      };

    provides.to-hosts.darwin.homebrew.casks = [ "tradingview" ];
  };
}
