{ den, ... }: {
  den.aspects.cli.archive = {
    includes = [ (den.batteries.unfree [ "unrar" ]) ];

    homeManager = { pkgs, ... }: {
      home.packages = with pkgs; [
        unrar
        zip
        unzip
        _7zip-zstd
        ouch
        cabextract
      ];
    };
  };
}
