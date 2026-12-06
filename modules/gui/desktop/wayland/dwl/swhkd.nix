{ den, ... }:
{
  den.aspects.gui.swhkd = {
    provides.to-hosts =
      { user, ... }:
      {
        nixos =
          { pkgs, ... }:
          let
            swhkd = pkgs.callPackage ./_swhkd/package.nix { };
          in
          {
            hardware.uinput.enable = true;
            users.groups.uinput.members = [ user.userName ];

            security.wrappers.swhkd = {
              source = "${swhkd}/bin/swhkd";
              owner = "root";
              group = "root";
              setuid = true;
            };

            environment.systemPackages = [ swhkd ];
          };
      };

    homeManager =
      {
        config,
        lib,
        pkgs,
        ...
      }:
      {
        config = lib.mkIf pkgs.stdenv.hostPlatform.isLinux (
          let
            target = "dwl-session.target";
            swhkd = pkgs.callPackage ./_swhkd/package.nix { };

            grim = lib.getExe pkgs.grim;
            slurp = lib.getExe pkgs.slurp;
            wlCopy = lib.getExe' pkgs.wl-clipboard "wl-copy";
            notify = lib.getExe' pkgs.libnotify "notify-send";
            playerctl = lib.getExe pkgs.playerctl;
            wpctl = lib.getExe' pkgs.wireplumber "wpctl";
            systemctl = lib.getExe' pkgs.systemd "systemctl";

            changevolume-wob = pkgs.writeShellApplication {
              name = "changevolume-wob";
              runtimeInputs = [
                pkgs.gawk
                pkgs.coreutils
              ];
              text = ''
                sock="''${XDG_RUNTIME_DIR:-/run/user/''$(id -u)}/wob.sock"
                case "''${1:-}" in
                  up)
                    ${wpctl} set-mute @DEFAULT_AUDIO_SINK@ 0
                    ${wpctl} set-volume @DEFAULT_AUDIO_SINK@ 5%+
                    ;;
                  down)
                    ${wpctl} set-mute @DEFAULT_AUDIO_SINK@ 0
                    ${wpctl} set-volume @DEFAULT_AUDIO_SINK@ 5%-
                    ;;
                  *)
                    echo "usage: changevolume-wob up|down" >&2
                    exit 1
                    ;;
                esac
                vol="$(${wpctl} get-volume @DEFAULT_AUDIO_SINK@)"
                percent="$(awk '{ printf "%d", $2 * 100 }' <<<"$vol")"
                if [ -S "$sock" ]; then
                  printf '%s\n' "$percent" > "$sock"
                fi
              '';
            };

            pmenu = pkgs.writeShellApplication {
              name = "dwl-pmenu";
              runtimeInputs = [
                pkgs.fuzzel
                pkgs.procps
              ];
              text = ''
                choice="$(printf 'logout\nshutdown\nreboot' | fuzzel --dmenu)" || exit 0
                case "$choice" in
                  logout) pkill dwl ;;
                  shutdown) ${systemctl} poweroff ;;
                  reboot) ${systemctl} reboot ;;
                esac
              '';
            };

            swhkd-help = pkgs.writeShellApplication {
              name = "swhkd-help";
              runtimeInputs = [
                pkgs.gawk
                pkgs.util-linux
                pkgs.fuzzel
              ];
              text = ''
                rc="''${XDG_CONFIG_HOME:-$HOME/.config}/swhkd/swhkdrc"
                awk <"$rc" '/^[[:alnum:]{]/ && last { print $0 "\t" last } { last = "" } /^#/ { last = $0 }' \
                  | column -t -s "$(printf '\t')" \
                  | fuzzel -dIw 60
              '';
            };

            colorpicker = pkgs.writeShellApplication {
              name = "dwl-colorpicker";
              runtimeInputs = [
                pkgs.hyprpicker
                pkgs.wl-clipboard
                pkgs.libnotify
              ];
              text = ''
                color="$(hyprpicker)"
                [ -z "$color" ] && exit 0
                printf '%s' "$color" | wl-copy
                notify-send -a "colorpicker" -u low -r 9991 -t 2000 "color picked" "$color"
              '';
            };

            screenshotDir = "$HOME/Pictures/Screenshots";
          in
          {
            home.packages = [
              swhkd
              changevolume-wob
              pmenu
              swhkd-help
              colorpicker
              pkgs.grim
              pkgs.slurp
              pkgs.wl-clipboard
              pkgs.libnotify
              pkgs.hyprpicker
              pkgs.playerctl
              pkgs.fuzzel
            ];

            xdg.configFile."swhkd/swhkdrc".text = ''
              # open default browser
              # zen-beta comes from gui.zen (user GUI profile), not this aspect
              super + w
                zen-beta

              # open default browser in private mode
              super + shift + w
                zen-beta --private-window

              # open clipboard history (dwl aspect's cliphist-fuzzel)
              super + c
                cliphist-fuzzel

              # open network settings (networking.networkManager installs this)
              super + n
                networkmanager_dmenu

              # lock screen (dwl aspect's dwl-lock)
              super + shift + x
                dwl-lock

              # power menu
              ctrl + shift + q
                dwl-pmenu

              ctrl + shift + x
                keepassxc &

              # swhkd bindings
              super + slash
                swhkd-help

              # screenshot: full screen -> clipboard
              super + p
                ${grim} - | ${wlCopy} && ${notify} -a "screenshot" -u low -r 9991 -t 2000 "screenshot" "copied to clipboard"

              # screenshot: full screen -> file
              super + shift + p
                FILE=${screenshotDir}/''$(date +%Y%m%d_%H%M%S).png && mkdir -p "${screenshotDir}" && ${grim} "''$FILE" && ${notify} -a "screenshot" -u low -r 9991 -t 2000 "screenshot" "saved to: ''$FILE"

              # screenshot: region select -> clipboard
              alt + p
                ${grim} -g "''$(${slurp})" - | ${wlCopy} && ${notify} -a "screenshot" -u low -r 9991 -t 2000 "screenshot" "copied to clipboard"

              # screenshot: region select -> file
              super + alt + p
                FILE=${screenshotDir}/''$(date +%Y%m%d_%H%M%S).png && mkdir -p "${screenshotDir}" && ${grim} -g "''$(${slurp})" "''$FILE" && ${notify} -a "screenshot" -u low -r 9991 -t 2000 "screenshot" "saved to: ''$FILE"

              # color picker -> clipboard
              alt + shift + p
                dwl-colorpicker

              # stop playing media
              XF86AudioStop
                ${playerctl} --all-players stop

              # stop playing media
              super + o
                ${playerctl} --all-players stop

              # toggle play-pause media
              XF86AudioPlay
                ${playerctl} play-pause

              # play previous song
              XF86AudioPrev
                ${playerctl} previous

              # play next song
              XF86AudioNext
                ${playerctl} next

              # increase and decrease volume
              {XF86AudioLowerVolume,XF86AudioRaiseVolume}
                changevolume-wob {down,up}

              # toggle audio mute and unmute
              XF86AudioMute
                ${wpctl} set-mute @DEFAULT_AUDIO_SINK@ toggle

              # toggle audio mute and unmute
              super + m
                ${wpctl} set-mute @DEFAULT_AUDIO_SINK@ toggle

              # toggle microphone mute and unmute
              XF86AudioMicMute
                ${wpctl} set-mute @DEFAULT_AUDIO_SOURCE@ toggle

              # increase and decrease brightness
              # TODO: changebrightness lives in the still-unpopulated cli.scripts _bin
              #XF86MonBrightness{Down,Up}
              #  changebrightness {down,up}

              # reload swhkd config
              super + shift + r
                ${systemctl} --user reload swhkd.service && ${notify} "swhkd" "config reloaded"
            '';

            systemd.user.services.swhkd = {
              Unit = {
                Description = "swhkd hotkey daemon for dwl";
                Documentation = [ "man:swhkd(1)" ];
                PartOf = [ target ];
                After = [ target ];
                Requisite = [ target ];
              };
              Service = {
                ExecStart = toString (
                  pkgs.writeShellScript "swhkd-start" ''
                    ${swhkd}/bin/swhks &
                    exec /run/wrappers/bin/swhkd -c ${config.xdg.configHome}/swhkd/swhkdrc
                  ''
                );
                ExecReload = "${lib.getExe' pkgs.coreutils "kill"} -HUP $MAINPID";
                Restart = "on-failure";
                RestartSec = "1";
                KillMode = "mixed";
              };
              Install.WantedBy = [ target ];
            };
          }
        );
      };
  };
}
