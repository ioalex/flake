{ config, ... }:
# let
#   inherit (config.vars) username;
# in
{
  den.aspects.desktop.greeter.nixos =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      systemctl = "${config.systemd.package}/bin/systemctl";
      sessions = "${config.services.displayManager.sessionData.desktops}/share/wayland-sessions";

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

      preservation.preserveAt."/persist".directories = [
        {
          directory = "/var/cache/tuigreet";
          user = "greeter";
          group = "greeter";
        }
      ];

      console = {
        earlySetup = true;
        font = "ter-v24n";
        keyMap = "us";
        packages = [ pkgs.terminus_font ];
      };
    };
}
