{
  den.aspects.dev.gup.homeManager = {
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
