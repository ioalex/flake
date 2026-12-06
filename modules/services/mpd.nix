{
  den.aspects.services.mpd = {
    homeManager =
      {
        config,
        lib,
        pkgs,
        ...
      }:
      lib.mkIf pkgs.stdenv.hostPlatform.isLinux {
        home.packages = [ pkgs.mpc ];

        services.mpd = {
          enable = true;
          dbFile = "${config.services.mpd.dataDir}/database";
          network.listenAddress = "${config.services.mpd.dataDir}/socket";
          extraConfig = ''
            log_file "syslog"
            auto_update "yes"
            restore_paused "yes"

            resampler {
              plugin "soxr"
              quality "very high"
              threads "0"
            }

            audio_output {
              type "pipewire"
              name "PipeWire Output"
            }

            audio_output {
              type "fifo"
              name "Visualiser Feed"
              path "/tmp/mpd.fifo"
              format "48000:16:2"
            }
          '';
        };

        services.mpdris2.enable = true;
      };
  };
}
