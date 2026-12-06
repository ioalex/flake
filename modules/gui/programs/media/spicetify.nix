{ den, inputs, ... }: {
  flake-file.inputs = {
    spicetify.url = "github:Gerg-L/spicetify-nix";
    spicetify.inputs.nixpkgs.follows = "nixpkgs";
    spicetify.inputs.systems.follows = "systems";
  };

  den.aspects.media.spicetify = {
    includes = [
      (den.batteries.unfree [ "spotify" ])
    ];

    homeManager =
      {
        pkgs,
        lib,
        ...
      }:
      let
        spicePkgs = inputs.spicetify.legacyPackages.${pkgs.stdenv.hostPlatform.system};
      in
      {
        imports = [ inputs.spicetify.homeManagerModules.spicetify ];

        programs.spicetify = {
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

        programs.spotify-player = {
          enable = true;
          settings = {
            theme = "dracula";
            client_id = "de118ea7db464a94a75afae16bcb2f82";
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

        xdg.configFile."spotify-flags.conf" = lib.mkIf pkgs.stdenv.hostPlatform.isLinux {
          text = ''
            --audio-api=pulseaudio
            --enable-wayland-ime
            --enable-features=UseOzonePlatform
            --ozone-platform=wayland
          '';
        };
      };
  };
}
