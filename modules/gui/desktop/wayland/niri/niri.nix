{ sources, ... }: {
  # Latest GitHub release of niri-pip (not every commit on main).
  nvfetcher.niri-pip = {
    src.github = "t1ktakdev/niri-pip";
    fetch.github = "t1ktakdev/niri-pip";
    cargo_lock = [ "Cargo.lock" ];
  };

  den.aspects.gui.niri = {
    homeManager =
      {
        config,
        lib,
        pkgs,
        ...
      }:
      let
        niri-pip = pkgs.callPackage ./_niri-pip/package.nix { inherit (sources pkgs) niri-pip; };
      in
      {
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
          niri-pip
        ];

        # niri-pip: makes browser PiP windows follow the focused workspace (niri has no sticky windows yet).
        # Store copy, so the Settings UI (niripip ui) can't rewrite it.
        xdg.configFile."niri-pip/config.toml" = config.dots.store ./_niri-pip/config.toml;

        systemd.user.services.niri-pip = {
          Unit = {
            Description = "niri Picture-in-Picture and sticky-window daemon";
            Documentation = "https://github.com/t1ktakdev/niri-pip";
            PartOf = [ "graphical-session.target" ];
            After = [ "graphical-session.target" ];
            Requisite = [ "graphical-session.target" ];
            # niri --session imports NIRI_SOCKET into the systemd user manager.
            ConditionEnvironment = "NIRI_SOCKET";
            StartLimitIntervalSec = 0;
          };
          Service = {
            ExecStart = lib.getExe' niri-pip "niripipd";
            Restart = "on-failure";
            RestartSec = 1;
            TimeoutStopSec = 5;
            NoNewPrivileges = true;
            UMask = "0077";
          };
          Install.WantedBy = [ "graphical-session.target" ];
        };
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
