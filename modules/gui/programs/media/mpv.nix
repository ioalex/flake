{
  den.aspects.gui.mpv = {
    homeManager =
      {
        config,
        lib,
        pkgs,
        ...
      }:
      let
        mkLuaScript =
          name: src:
          pkgs.runCommand "mpv-script-${name}" { passthru.scriptName = "${name}.lua"; } ''
            mkdir -p $out/share/mpv/scripts
            cp ${src} $out/share/mpv/scripts/${name}.lua
          '';

        openAnilist = pkgs.writers.writePython3Bin "open-anilist-page" {
          libraries = with pkgs.python3Packages; [
            guessit
            requests
          ];
          doCheck = false;
        } (builtins.readFile ./_mpv/scripts/open-anilist-page.py);
      in
      {
        programs.mpv = {
          enable = true;

          extraMakeWrapperArgs = [
            "--prefix"
            "PATH"
            ":"
            (lib.makeBinPath [
              openAnilist
              pkgs.xdg-utils
            ])
          ];

          scripts = [
            pkgs.mpvScripts.mpris
            pkgs.mpvScripts.thumbfast
            pkgs.mpvScripts.uosc
            (mkLuaScript "screensaver" ./_mpv/scripts/screensaver.lua)
            (mkLuaScript "skip-intro" ./_mpv/scripts/skip-intro.lua)
            (mkLuaScript "open-anilist-page" ./_mpv/scripts/open-anilist-page.lua)
          ];

          config = {
            profile = "high-quality";
            vo = "gpu-next";
            gpu-api = "vulkan";
            hwdec = "auto-safe";
            hwdec-codecs = "all";
            video-sync = "display-resample";
            interpolation = true;
            tscale = "oversample";
            geometry = "50%:50%";
            ontop = true;
            keep-open = true;
            save-position-on-quit = true;
            osc = false;
            osd-bar = false;
            border = false;
            volume-max = 150;
            sub-visibility = true;
            sub-auto = "fuzzy";
            sub-bold = true;
            sub-font = "Helvetica";
            sub-font-size = 50;
            slang = "en,eng";
            alang = "jpn,jp,en,eng";
            audio-file-auto = "fuzzy";
            screenshot-format = "png";
            screenshot-png-compression = 4;
            screenshot-high-bit-depth = true;
            screenshot-tag-colorspace = true;
            screenshot-directory = "${config.home.homeDirectory}/Pictures/Screenshots/mpv";
            screenshot-template = "%F - [%P]v%#01n";
            ytdl-format = "bestvideo[height<=?1440]+bestaudio/best";
          };

          bindings = {
            RIGHT = "seek 10";
            LEFT = "seek -10";
            UP = "seek 60";
            DOWN = "seek -60";
            l = "seek 10";
            h = "seek -10";
            j = "seek 60";
            k = "seek -60";
            "Shift+RIGHT" = "no-osd seek 1 exact";
            "Shift+LEFT" = "no-osd seek -1 exact";
            "Shift+UP" = "no-osd seek 5 exact";
            "Shift+DOWN" = "no-osd seek -5 exact";
            "Ctrl+LEFT" = "no-osd sub-seek -1";
            "Ctrl+RIGHT" = "no-osd sub-seek 1";
            PGUP = "seek 600";
            PGDWN = "seek -600";
            "Shift+PGUP" = "add chapter 1";
            "Shift+PGDWN" = "add chapter -1";
            "." = "frame-step";
            "," = "frame-back-step";
            MBTN_LEFT = "ignore";
            MBTN_LEFT_DBL = "cycle fullscreen";
            MBTN_RIGHT = "cycle pause";
            MBTN_BACK = "playlist-prev";
            MBTN_FORWARD = "playlist-next";
            WHEEL_UP = "seek 10";
            WHEEL_DOWN = "seek -10";
            WHEEL_LEFT = "add volume -2";
            WHEEL_RIGHT = "add volume 2";
            m = "cycle mute";
            SHARP = "cycle audio";
            "[" = "multiply speed 1/1.1";
            "]" = "multiply speed 1.1";
            "{" = "multiply speed 0.5";
            "}" = "multiply speed 2.0";
            BS = "set speed 1.0";
            "Alt++" = "add video-zoom 0.1";
            "Alt+-" = "add video-zoom -0.1";
            "Alt+BS" = "set video-zoom 0 ; set video-pan-x 0 ; set video-pan-y 0";
            q = "quit";
            Q = "quit-watch-later";
            "ctrl+c" = "quit 4";
            ESC = "set fullscreen no";
            p = "cycle pause";
            SPACE = "cycle pause";
            ">" = "playlist-next";
            "<" = "playlist-prev";
            ENTER = "playlist-next";
            O = "no-osd cycle-values osd-level 3 1";
            o = "osd";
            P = "show-progress";
            I = "show-text \"\${filename}\"";
            r = "add sub-pos -1";
            R = "add sub-pos 1";
            v = "cycle sub-visibility";
            T = "cycle ontop";
            f = "cycle fullscreen";
            s = "screenshot";
            S = "screenshot video";
            "Ctrl+s" = "screenshot window";
            X = "stop";
            F1 = "seek 10 absolute-percent";
            F2 = "seek 20 absolute-percent";
            F3 = "seek 30 absolute-percent";
            F4 = "seek 40 absolute-percent";
            F5 = "seek 50 absolute-percent";
            F6 = "seek 60 absolute-percent";
            F7 = "seek 70 absolute-percent";
            F8 = "seek 80 absolute-percent";
            F9 = "seek 90 absolute-percent";
            "CTRL+1" =
              ''no-osd change-list glsl-shaders set "~~/shaders/Anime4K_Clamp_Highlights.glsl;~~/shaders/Anime4K_Restore_CNN_VL.glsl;~~/shaders/Anime4K_Upscale_CNN_x2_VL.glsl;~~/shaders/Anime4K_AutoDownscalePre_x2.glsl;~~/shaders/Anime4K_AutoDownscalePre_x4.glsl;~~/shaders/Anime4K_Upscale_CNN_x2_M.glsl"; show-text "Anime4K: Mode A (HQ)"'';
            "CTRL+2" =
              ''no-osd change-list glsl-shaders set "~~/shaders/Anime4K_Clamp_Highlights.glsl;~~/shaders/Anime4K_Restore_CNN_Soft_VL.glsl;~~/shaders/Anime4K_Upscale_CNN_x2_VL.glsl;~~/shaders/Anime4K_AutoDownscalePre_x2.glsl;~~/shaders/Anime4K_AutoDownscalePre_x4.glsl;~~/shaders/Anime4K_Upscale_CNN_x2_M.glsl"; show-text "Anime4K: Mode B (HQ)"'';
            "CTRL+3" =
              ''no-osd change-list glsl-shaders set "~~/shaders/Anime4K_Clamp_Highlights.glsl;~~/shaders/Anime4K_Upscale_Denoise_CNN_x2_VL.glsl;~~/shaders/Anime4K_AutoDownscalePre_x2.glsl;~~/shaders/Anime4K_AutoDownscalePre_x4.glsl;~~/shaders/Anime4K_Upscale_CNN_x2_M.glsl"; show-text "Anime4K: Mode C (HQ)"'';
            "CTRL+4" =
              ''no-osd change-list glsl-shaders set "~~/shaders/Anime4K_Clamp_Highlights.glsl;~~/shaders/Anime4K_Restore_CNN_VL.glsl;~~/shaders/Anime4K_Upscale_CNN_x2_VL.glsl;~~/shaders/Anime4K_Restore_CNN_M.glsl;~~/shaders/Anime4K_AutoDownscalePre_x2.glsl;~~/shaders/Anime4K_AutoDownscalePre_x4.glsl;~~/shaders/Anime4K_Upscale_CNN_x2_M.glsl"; show-text "Anime4K: Mode A+A (HQ)"'';
            "CTRL+5" =
              ''no-osd change-list glsl-shaders set "~~/shaders/Anime4K_Clamp_Highlights.glsl;~~/shaders/Anime4K_Restore_CNN_Soft_VL.glsl;~~/shaders/Anime4K_Upscale_CNN_x2_VL.glsl;~~/shaders/Anime4K_AutoDownscalePre_x2.glsl;~~/shaders/Anime4K_AutoDownscalePre_x4.glsl;~~/shaders/Anime4K_Restore_CNN_Soft_M.glsl;~~/shaders/Anime4K_Upscale_CNN_x2_M.glsl"; show-text "Anime4K: Mode B+B (HQ)"'';
            "CTRL+6" =
              ''no-osd change-list glsl-shaders set "~~/shaders/Anime4K_Clamp_Highlights.glsl;~~/shaders/Anime4K_Upscale_Denoise_CNN_x2_VL.glsl;~~/shaders/Anime4K_AutoDownscalePre_x2.glsl;~~/shaders/Anime4K_AutoDownscalePre_x4.glsl;~~/shaders/Anime4K_Restore_CNN_M.glsl;~~/shaders/Anime4K_Upscale_CNN_x2_M.glsl"; show-text "Anime4K: Mode C+A (HQ)"'';
            "CTRL+7" =
              ''no-osd change-list glsl-shaders set "~~/shaders/Ani4Kv2_ArtCNN_C4F32_i2_CMP.glsl"; show-text "Ani4Kv2_ArtCNN"'';
            "CTRL+8" =
              ''no-osd change-list glsl-shaders set "~~/shaders/ArtCNN_C4F16.glsl;~~/shaders/adaptive-sharpen.glsl"; show-text "ArtCNN C4F16 + Adaptive Sharpen"'';
            "CTRL+0" = ''no-osd change-list glsl-shaders clr ""; show-text "GLSL shaders cleared"'';
          };
        };
      };

    homeLinux = { pkgs, ... }: { home.packages = [ pkgs.mpv-handler ]; };
  };
}
