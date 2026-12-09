{
  den.aspects.gui.niri = {
    homeManager = { config, pkgs, ... }: {
      xdg.configFile."niri/config.kdl" =
        config.dots.live "modules/gui/desktop/wayland/niri/_niri/config.kdl";

      home.packages = [
        (pkgs.writeShellApplication {
          name = "niri-focus-or-spawn";
          runtimeInputs = [ pkgs.jq ];
          text = ''
            # Focus the most recently used window whose app_id matches $1, else run the rest of the args.
            re="$1"; shift
            id=$(niri msg -j windows | jq -r --arg re "$re" '
              [.[] | select((.app_id // "") | test($re))]
              | sort_by(.focus_timestamp.secs // 0) | last | .id // empty')
            if [ -n "$id" ]; then
              niri msg action focus-window --id "$id"
            else
              exec "$@"
            fi
          '';
        })
      ];
    };

    provides.to-hosts = { user, ... }: {
      nixos = { pkgs, ... }: {
        programs.niri = {
          enable = true;
          useNautilus = false;
        };

        environment.systemPackages = [
          pkgs.xwayland-satellite
          pkgs.ddcutil
        ];
        hardware.i2c.enable = true;
        users.groups.i2c.members = [ user.userName ];

        xdg.sounds.enable = true;
      };
    };
  };
}
