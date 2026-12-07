{
  den.aspects.gui.aerospace.provides.to-users.homeManager =
    { lib, pkgs, ... }:
    let
      aerospaceBin = lib.getExe pkgs.aerospace;
      app = appId: { app-id = appId; };
      pipSticky = pkgs.writeShellScript "aerospace-pip-sticky" ''
        current_workspace="$(${aerospaceBin} list-workspaces --focused)"
        ${aerospaceBin} list-windows --all \
          | grep -E "(Picture-in-Picture|Picture in Picture)" \
          | awk '{print $1}' \
          | while read -r window_id; do
              if [ -n "$window_id" ]; then
                ${aerospaceBin} move-node-to-workspace --window-id "$window_id" "$current_workspace"
              fi
            done
      '';
    in
    {
      programs.aerospace = {
        enable = true;
        launchd.enable = true;

        settings = {
          config-version = 2;
          exec-on-workspace-change = [ pipSticky ];
          enable-normalization-flatten-containers = true;
          enable-normalization-opposite-orientation-for-nested-containers = true;
          accordion-padding = 30;
          default-root-container-layout = "tiles";
          default-root-container-orientation = "auto";
          on-focused-monitor-changed = [ "move-mouse monitor-lazy-center" ];
          automatically-unhide-macos-hidden-apps = true;
          key-mapping.preset = "qwerty";

          persistent-workspaces = [
            "1"
            "2"
            "3"
            "4"
            "5"
            "6"
            "7"
            "8"
            "9"
          ];

          gaps = {
            inner = {
              horizontal = 10;
              vertical = 10;
            };
            outer = {
              left = 10;
              bottom = 10;
              top = 10;
              right = 10;
            };
          };

          mode.main.binding = {
            alt-slash = "layout tiles horizontal vertical";
            alt-comma = "layout accordion horizontal vertical";

            alt-h = "focus left";
            alt-j = "focus down";
            alt-k = "focus up";
            alt-l = "focus right";

            alt-f = "fullscreen";
            alt-shift-r = [
              "reload-config"
              ''exec-and-forget osascript -e 'display dialog "config reloaded" with title "AeroSpace" giving up after 1' ''
            ];

            alt-shift-h = "move left";
            alt-shift-j = "move down";
            alt-shift-k = "move up";
            alt-shift-l = "move right";

            alt-shift-left = "join-with left";
            alt-shift-down = "join-with down";
            alt-shift-up = "join-with up";
            alt-shift-right = "join-with right";

            alt-minus = "resize smart -50";
            alt-equal = "resize smart +50";

            alt-1 = "workspace 1";
            alt-2 = "workspace 2";
            alt-3 = "workspace 3";
            alt-4 = "workspace 4";
            alt-5 = "workspace 5";
            alt-6 = "workspace 6";
            alt-7 = "workspace 7";
            alt-8 = "workspace 8";
            alt-9 = "workspace 9";

            alt-shift-1 = "move-node-to-workspace 1";
            alt-shift-2 = "move-node-to-workspace 2";
            alt-shift-3 = "move-node-to-workspace 3";
            alt-shift-4 = "move-node-to-workspace 4";
            alt-shift-5 = "move-node-to-workspace 5";
            alt-shift-6 = "move-node-to-workspace 6";
            alt-shift-7 = "move-node-to-workspace 7";
            alt-shift-8 = "move-node-to-workspace 8";
            alt-shift-9 = "move-node-to-workspace 9";

            alt-tab = "workspace-back-and-forth";
            alt-shift-tab = "move-workspace-to-monitor --wrap-around next";

            alt-shift-semicolon = "mode service";
          };

          mode.service.binding = {
            esc = [
              "reload-config"
              ''exec-and-forget osascript -e 'display dialog "config reloaded" with title "AeroSpace" giving up after 1' ''
              "mode main"
            ];
            r = [
              "flatten-workspace-tree"
              "mode main"
            ];
            f = [
              "layout floating tiling"
              "mode main"
            ];
            backspace = [
              "close-all-windows-but-current"
              "mode main"
            ];
          };

          on-window-detected = [
            {
              "if" = (app "app.zen-browser.zen") // {
                window-title-regex-substring = "Picture-in-Picture";
              };
              run = [
                "layout tiling"
                "move-node-to-workspace 1"
              ];
            }
            {
              "if" = app "app.zen-browser.zen";
              run = "move-node-to-workspace 1";
            }

            {
              "if" = app "com.apple.finder";
              run = [
                "layout floating"
                "move-node-to-workspace 1"
              ];
            }
            {
              "if" = app "com.apple.ActivityMonitor";
              run = [
                "layout floating"
                "move-node-to-workspace 1"
              ];
            }
            {
              "if" = app "com.apple.AppStore";
              run = [
                "layout floating"
                "move-node-to-workspace 1"
              ];
            }
            {
              "if" = app "com.apple.systempreferences";
              run = "layout floating";
            }
            {
              "if" = app "com.apple.SystemSettings";
              run = "layout floating";
            }
            {
              "if".window-title-regex-substring = "Preferences";
              run = "layout floating";
            }
            {
              "if" = app "com.apple.Automator";
              run = "layout floating";
            }
            {
              "if" = app "com.apple.FaceTime";
              run = "layout floating";
            }
            {
              "if" = app "com.runningwithcrayons.Alfred";
              run = "layout floating";
            }
            {
              "if" = app "org.keepassxc.keepassxc";
              run = "layout floating";
            }
            {
              "if" = app "com.binarynights.ForkLift";
              run = "layout floating";
            }
            {
              "if" = app "com.colliderli.iina";
              run = "layout floating";
            }
            {
              "if" = app "com.renfei.SnippetsLab";
              run = "layout floating";
            }

            {
              "if" = app "com.mitchellh.ghostty";
              run = [
                "layout tiling"
                "move-node-to-workspace 2"
              ];
            }
            {
              "if" = app "com.apple.Notes";
              run = "move-node-to-workspace 2";
            }
            {
              "if" = app "com.readdle.SparkDesktop.appstore";
              run = "move-node-to-workspace 2";
            }

            {
              "if" = app "com.flexibits.fantastical2.mac";
              run = "move-node-to-workspace 3";
            }
            {
              "if" = app "com.quora.poe.electron";
              run = "move-node-to-workspace 3";
            }
            {
              "if" = app "com.anthropic.claudefordesktop";
              run = "move-node-to-workspace 3";
            }
            {
              "if" = app "com.apple.Safari";
              run = "move-node-to-workspace 3";
            }

            {
              "if" = app "md.obsidian";
              run = "move-node-to-workspace 4";
            }
            {
              "if" = app "dev.zed.Zed";
              run = "move-node-to-workspace 4";
            }
            {
              "if" = app "com.vscodium";
              run = "move-node-to-workspace 4";
            }

            {
              "if" = app "com.spotify.client";
              run = "move-node-to-workspace 9";
            }
            {
              "if" = app "dev.vencord.vesktop";
              run = "move-node-to-workspace 9";
            }
          ];
        };
      };
    };
}
