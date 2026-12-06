{
  den.aspects.gaming.mangohud = {
    provides.to-users.homeManager =
      { lib, pkgs, ... }:
      lib.mkIf pkgs.stdenv.hostPlatform.isLinux (
        let
          refresh = 240;
          vrrCap = refresh - (refresh * refresh / 3600);
        in
        {
          stylix.targets.mangohud.enable = true;

          programs.mangohud = {
            enable = true;
            settings = {
              vulkan_present_mode = "immediate";
              vsync = 1;
              gl_vsync = 0;
              fps_limit_method = "late";
              fps_limit = [
                vrrCap
                refresh
                165
                120
                60
                0
              ];

              preset = [
                1
                2
                3
              ];

              position = "top-left";
              background_alpha = lib.mkForce 0.2;
              round_corners = 8;
              font_size = lib.mkForce 18;
              table_columns = 3;
              width = 260;

              toggle_fps_limit = "Shift_L+F1";
              toggle_preset = "Shift_L+F2";
            };
          };

          xdg.configFile."MangoHud/presets.conf" = {
            force = true;
            text = ''
              [preset 1]
              no_display

              [preset 2]
              fps_only

              [preset 3]
              cpu_stats=0
              gpu_stats
              fps
              frametime
              frame_timing=0
              fps_metrics=avg,0.01
            '';
          };
        }
      );
  };
}
