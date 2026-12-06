{ den, ... }:
let
  target = "dwl-session.target";

  wallpaper = "/home/alex/Pictures/Wallpapers/current.jpg";

  ipc = false;
in
{
  den.aspects.gui.dwl = {
    includes = with den.aspects.gui; [
      mako
      wob
      wlsunset
      cliphist
      swhkd
    ];

    provides.to-hosts.nixos =
      { pkgs, ... }:
      {
        programs.dwl = {
          enable = true;
          # Your patched build: keep config.h in modules/gui/wayland/_dwl/
          # (import-tree skips `_` dirs) and point the package at it:
          # package = pkgs.dwl.override { configH = ./_dwl/config.h; };
        };

        xdg.portal.wlr.enable = true;

        security.pam.services.waylock = { };
      };

    homeManager =
      { lib, pkgs, ... }:
      let
        dwlb = lib.getExe pkgs.dwlb;
        wlopm = lib.getExe pkgs.wlopm;

        lock = pkgs.writeShellScriptBin "dwl-lock" ''
          ${pkgs.procps}/bin/pgrep -x waylock >/dev/null && exit 0
          exec ${lib.getExe pkgs.waylock} -fork-on-lock \
            -init-color 0x282828 -input-color 0x504945 -fail-color 0xcc241d
        '';

        idleLock = pkgs.writeShellScript "dwl-idle-lock" ''
          ${lib.getExe pkgs.playerctl} status 2>/dev/null | ${pkgs.gnugrep}/bin/grep -q Playing && exit 0
          exec ${lib.getExe lock}
        '';

        status = pkgs.writeShellApplication {
          name = "dwlb-status";
          runtimeInputs = [
            pkgs.coreutils
            pkgs.gawk
          ];
          text = ''
            while :; do
              mem="$(awk '/MemTotal/ {t=$2} /MemAvailable/ {a=$2} END {printf "%.1fG", (t-a)/1048576}' /proc/meminfo)"
              printf '%s | %s\n' "$mem" "$(date '+%a %d %b %H:%M')"
              sleep 20
            done
          '';
        };

        barFlags = [
          "-font"
          "JetBrainsMono Nerd Font Mono:size=11"
          "-active-fg-color"
          "#282828"
          "-active-bg-color"
          "#d5c4a1"
          "-occupied-fg-color"
          "#d5c4a1"
          "-occupied-bg-color"
          "#3c3836"
          "-inactive-fg-color"
          "#a89984"
          "-inactive-bg-color"
          "#282828"
          "-urgent-fg-color"
          "#282828"
          "-urgent-bg-color"
          "#fb4934"
          "-middle-bg-color"
          "#282828"
          "-middle-bg-color-selected"
          "#3c3836"
        ];

        unit = description: service: {
          Unit = {
            Description = description;
            PartOf = [ target ];
            After = [ target ];
            Requisite = [ target ];
          };
          Service = {
            Restart = "on-failure";
          }
          // service;
          Install.WantedBy = [ target ];
        };

        clipPicker = pkgs.writeShellApplication {
          name = "cliphist-fuzzel";
          runtimeInputs = with pkgs; [
            cliphist
            fuzzel
            wl-clipboard
          ];
          text = "cliphist list | fuzzel --dmenu | cliphist decode | wl-copy";
        };
      in
      {
        home.packages = [
          pkgs.dwlb
          pkgs.waylock
          lock
          clipPicker
        ];

        systemd.user.services = {
          dwlb = unit "dwlb status bar for dwl" {
            ExecStart =
              if ipc then
                "${dwlb} -ipc ${lib.escapeShellArgs barFlags}"
              else
                toString (
                  pkgs.writeShellScript "dwlb-with-status" ''
                    ${lib.getExe status} | ${dwlb} -no-ipc ${lib.escapeShellArgs barFlags}
                  ''
                );
          };

          dwlb-status = lib.mkIf ipc (
            lib.recursiveUpdate (unit "dwlb status text" {
              ExecStart = toString (
                pkgs.writeShellScript "dwlb-status-push" ''
                  ${lib.getExe status} | while IFS= read -r line; do
                    ${dwlb} -status all "$line"
                  done
                ''
              );
            }) { Unit.Requires = [ "dwlb.service" ]; }
          );

          swaybg = unit "Wallpaper for dwl" {
            ExecStart = lib.escapeShellArgs (
              [ (lib.getExe pkgs.swaybg) ]
              ++ (
                if wallpaper != null then
                  [
                    "-i"
                    wallpaper
                    "-m"
                    "fill"
                  ]
                else
                  [
                    "-c"
                    "#282828"
                  ]
              )
            );
          };

          polkit-gnome = unit "PolicyKit agent for dwl" {
            ExecStart = "${pkgs.polkit_gnome}/libexec/polkit-gnome-authentication-agent-1";
          };

          swayidle.Unit.Requisite = [ target ];
        };

        services.swayidle = {
          enable = true;
          systemdTargets = [ target ];
          timeouts = [
            {
              timeout = 600;
              command = toString idleLock;
            }
            {
              timeout = 610;
              command = "${wlopm} --off '*'";
              resumeCommand = "${wlopm} --on '*'";
            }
          ];
          events = {
            before-sleep = lib.getExe lock;
            lock = lib.getExe lock; # loginctl lock-session
            after-resume = "${wlopm} --on '*'";
          };
        };
      };
  };
}
