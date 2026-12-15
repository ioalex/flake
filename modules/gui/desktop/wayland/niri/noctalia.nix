let
  # "wallpaper" derives the palette from the current wallpaper;
  # "builtin" restores the Gruvbox palette set below.
  themeSource = "wallpaper";
in
{
  den.aspects.gui.noctalia.homeManager = { config, ... }: {
    programs.noctalia = {
      enable = true;
      systemd.enable = true;

      settings = {
        theme = {
          mode = "dark";
          source = themeSource;
          builtin = "Gruvbox"; # used when themeSource = "builtin"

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
          thickness = 26;
          radius = 0;
          margin_ends = 0;
          margin_edge = 0;
          shadow = false;
          start = [
            "workspaces"
            "active_window"
          ];
          center = [ "clock" ];
          end = [
            "media"
            "tray"
            "notifications"
            "network"
            "bluetooth"
            "volume"
            "battery"
          ];
        };

        # Per-widget settings live under widget.<name>; anything under
        # bar.<name> is treated as another bar.
        widget = {
          workspaces = {
            hide_when_empty = true;
            labels_only_when_occupied = true;
          };
          active_window.display = "text_only";
          media = {
            hide_when_no_media = true;
            hide_when_idle = true;
          };
          tray.drawer = true;
          notifications.hide_when_no_unread = true;
          network.show_label = false;
          bluetooth.hide_when_no_connected_device = true;
          volume.peek = true;
          # system battery only if exists
          battery.device = "BAT0";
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
