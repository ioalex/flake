{
  den.aspects.gui.noctalia.homeManager = { config, ... }: {
    programs.noctalia = {
      enable = true;
      systemd.enable = true;

      settings = {
        theme = {
          mode = "dark";
          source = "builtin";
          builtin = "Gruvbox";

          templates = {
            enable_builtin_templates = true;
            builtin_ids = [ "luciole" ];
          };
        };

        shell = {
          polkit_agent = true;
          telemetry_enabled = false;
          clipboard_enabled = true;
          launch_apps_as_systemd_services = true;
          corner_radius_scale = 0.0;
          font_family = "JetBrainsMono Nerd Font";
        };

        location = {
          auto_locate = false;
          latitude = -37.8;
          longitude = 144.9;
        };

        nightlight = {
          enabled = true;
          temperature_day = 6500;
          temperature_night = 5000;
        };

        brightness.enable_ddcutil = true;

        bar.main = {
          position = "top";
          thickness = 30;
          radius = 0;
          margin_ends = 0;
          margin_edge = 0;
          shadow = false;
          start = [
            "launcher"
            "workspaces"
            "active_window"
          ];
          center = [ "clock" ];
          end = [
            "media"
            "tray"
            "notifications"
            "clipboard"
            "network"
            "bluetooth"
            "volume"
            "brightness"
            "nightlight"
            "control-center"
            "session"
          ];
        };

        wallpaper = {
          enabled = true;
          directory = "${config.home.homeDirectory}/Pictures/Wallpapers";
        };
        backdrop.enabled = true;

        lockscreen = {
          enabled = true;
          lock_before_suspend = true;
        };

        idle.behavior = {
          lock = {
            enabled = true;
            timeout = 600;
            action = "lock";
          };
          screen-off = {
            enabled = true;
            timeout = 660;
            action = "screen_off";
          };
        };
      };
    };
  };
}
