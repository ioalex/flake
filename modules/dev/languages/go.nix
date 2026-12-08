{
  den.aspects.dev.go.homeManager = { config, pkgs, ... }: {
    programs.go = {
      enable = true;
      env = {
        GOPATH = "${config.xdg.dataHome}/go";
        GOBIN = "${config.xdg.dataHome}/go/bin";
        GOMODCACHE = "${config.xdg.cacheHome}/go/mod";
        GOCACHE = "${config.xdg.cacheHome}/go-build";
      };
    };

    home.sessionPath = [ "${config.xdg.dataHome}/go/bin" ];

    home.packages = [ pkgs.gogup ];

    xdg.configFile."gup/gup.json".text = builtins.toJSON {
      schema_version = 1;
      packages = [
        {
          name = "bunnyfetch";
          import_path = "github.com/Rosettea/bunnyfetch";
          version = "v0.2.0";
          channel = "latest";
        }
        {
          name = "keyb";
          import_path = "github.com/kencx/keyb";
          version = "v0.8.0";
          channel = "latest";
        }
      ];
    };
  };
}
