_:
# let
#   inherit (config.vars) username;
# in
{
  den.aspects.desktop.greeter = {
    nixos =
      {
        config,
        lib,
        pkgs,
        ...
      }:
      let
        sessions = "${config.services.displayManager.sessionData.desktops}/share/wayland-sessions";
        systemctl = "${config.systemd.package}/bin/systemctl";
        # Gruvbox 16 ANSI colours
        theme = lib.concatStringsSep ";" [
          "border=yellow"
          "text=white"
          "prompt=green"
          "time=gray"
          "action=gray"
          "button=yellow"
          "container=black"
          "input=white"
        ];
      in
      {
        services.greetd = {
          enable = true;
          useTextGreeter = true;
          settings = {
            # initial_session = lib.mkIf config.programs.niri.enable {
            #   user = username;
            #   command = "${config.programs.niri.package}/bin/niri-session";
            # };
            default_session = {
              user = "greeter";
              command = lib.escapeShellArgs (
                [
                  (lib.getExe pkgs.tuigreet)
                  "--time"
                  "--time-format"
                  "%a %d %b  %H:%M"
                  "--greeting"
                  config.networking.hostName
                  "--remember"
                  "--remember-user-session"
                  "--asterisks"
                  "--sessions"
                  sessions
                  "--theme"
                  theme
                  "--width"
                  "64"
                  "--window-padding"
                  "2"
                  "--container-padding"
                  "2"
                  "--power-shutdown"
                  "${systemctl} poweroff"
                  "--power-reboot"
                  "${systemctl} reboot"
                ]
                ++ lib.optionals config.programs.niri.enable [
                  "--cmd"
                  "${config.programs.niri.package}/bin/niri-session"
                ]
              );
            };
          };
        };

        services.xserver.xkb = {
          layout = "us";
          options = "caps:escape";
        };

        console = {
          earlySetup = true;
          font = "ter-v24n";
          useXkbConfig = true;
          packages = [ pkgs.terminus_font ];
        };
      };

    persist.directories = [
      {
        directory = "/var/cache/tuigreet";
        user = "greeter";
        group = "greeter";
      }
    ];
  };
}
