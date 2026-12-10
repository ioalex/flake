{
  den.aspects.services.playerctld = {
    homeManager.services.playerctld.enable = true;

    homeLinux = { pkgs, ... }: {
      home.packages = [ pkgs.mpris-notifier ];

      xdg.configFile."mpris-notifier/config.toml".source =
        (pkgs.formats.toml { }).generate "mpris-notifier.toml"
          {
            subject_format = "{track}";
            body_format = "{artist} ⚬ {album}";
            join_string = ", ";
            enable_album_art = true;
            album_art_deadline = 1000;
          };
    };
  };
}
