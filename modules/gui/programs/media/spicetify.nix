{ den, inputs, ... }: {
  flake-file.inputs = {
    spicetify = {
      url = "github:Gerg-L/spicetify-nix";
      inputs = {
        nixpkgs.follows = "nixpkgs";
        systems.follows = "systems";
      };
    };
  };

  den.aspects.media.spicetify = {
    includes = [ (den.batteries.unfree [ "spotify" ]) ];

    homeManager =
      {
        config,
        lib,
        pkgs,
        ...
      }:
      let
        haveClientId = builtins.pathExists secretsFile;
        secretsFile = ../../../../secrets/${config.home.username}.yaml;
        spicePkgs = inputs.spicetify.legacyPackages.${pkgs.stdenv.hostPlatform.system};
      in
      {
        sops.secrets.spotify-client-id = lib.mkIf haveClientId {
          sopsFile = secretsFile;
          mode = "0400";
        };

        imports = [ inputs.spicetify.homeManagerModules.spicetify ];

        programs = {
          spicetify = {
            enable = true;
            enabledExtensions = with spicePkgs.extensions; [
              adblockify
              hidePodcasts
              shuffle
              powerBar
              madeForYouShortcut
              sessionStats
              focusMode
            ];
            theme = spicePkgs.themes.onepunch;
            colorScheme = "dark";
          };

          spotify-player = {
            enable = true;
            settings = {
              client_id_command = lib.mkIf haveClientId {
                command = lib.getExe' pkgs.coreutils "cat";
                args = [ config.sops.secrets.spotify-client-id.path ];
              };

              theme = "dracula";
              client_port = 8080;
              login_redirect_uri = "http://127.0.0.1:8888/login";
              playback_format = "{status} {track} • {artists} {liked}\n{album}\n{metadata}";
              playback_metadata_fields = [
                "repeat"
                "shuffle"
                "volume"
                "device"
              ];
              notify_timeout_in_secs = 0;
              tracks_playback_limit = 50;
              app_refresh_duration_in_ms = 32;
              playback_refresh_duration_in_ms = 0;
              page_size_in_rows = 20;
              play_icon = "▶";
              pause_icon = "▌▌";
              liked_icon = "♥";
              border_type = "Plain";
              progress_bar_type = "Rectangle";
              cover_img_length = 9;
              cover_img_width = 5;
              cover_img_scale = 1.0;
              enable_media_control = false;
              enable_streaming = "Always";
              enable_notify = true;
              enable_cover_image_cache = true;
              default_device = "spotify-player";
              notify_streaming_only = false;
              seek_duration_secs = 5;
              sort_artist_albums_by_type = false;
              notify_format = {
                summary = "{track} • {artists}";
                body = "{album}";
              };
              layout = {
                playback_window_position = "Top";
                playback_window_height = 6;
                library = {
                  playlist_percent = 40;
                  album_percent = 40;
                };
              };
              device = {
                name = "spotify-player";
                device_type = "speaker";
                volume = 70;
                bitrate = 320;
                audio_cache = false;
                normalization = false;
                autoplay = false;
              };
            };
          };
        };
      };

    homeLinux.xdg.configFile."spotify-flags.conf".text = ''
      --audio-api=pulseaudio
      --enable-wayland-ime
      --enable-features=UseOzonePlatform
      --ozone-platform=wayland
    '';
  };
}
