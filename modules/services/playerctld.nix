{
  den.aspects.services.playerctld = {
    homeManager =
      { lib, pkgs, ... }:
      let
        linux = pkgs.stdenv.hostPlatform.isLinux;
      in
      {
        services.playerctld.enable = true;

        home.packages = lib.optionals linux [ pkgs.mpris-notifier ];

        xdg.configFile."mpris-notifier/config.toml" = lib.mkIf linux {
          source = (pkgs.formats.toml { }).generate "mpris-notifier.toml" {
            subject_format = "{track}";
            body_format = "{artist} ⚬ {album}";
            join_string = ", ";
            enable_album_art = true;
            album_art_deadline = 1000;
          };
        };
      };
  };
}
