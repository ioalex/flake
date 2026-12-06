{
  den.aspects.gui.foot.homeManager =
    { lib, pkgs, ... }:
    {
      programs.foot = {
        enable = true;
        server.enable = true;
        settings = {
          main = {
            login-shell = "no";
            font = "JetBrainsMono Nerd Font Mono:size=15";
            font-size-adjustment = 1;
            box-drawings-uses-font-glyphs = "yes";
            selection-target = "clipboard";
            pad = "14x14";
            dpi-aware = "yes";
          };
          colors-dark = {
            alpha = 0.8;
            foreground = "ebdbb2";
            background = "282828";
            regular0 = "282828";
            regular1 = "cc241d";
            regular2 = "98971a";
            regular3 = "d79921";
            regular4 = "458588";
            regular5 = "b16286";
            regular6 = "689d6a";
            regular7 = "a89984";
            bright0 = "928374";
            bright1 = "fb4934";
            bright2 = "b8bb26";
            bright3 = "fabd2f";
            bright4 = "83a598";
            bright5 = "d3869b";
            bright6 = "8ec07c";
            bright7 = "ebdbb2";
          };
          scrollback = {
            lines = 10000;
            multiplier = "3.0";
          };
          mouse = {
            hide-when-typing = "yes";
          };
          csd = {
            preferred = "server";
          };
        };
      };

      xdg.terminal-exec = lib.mkIf pkgs.stdenv.hostPlatform.isLinux {
        enable = true;
        settings.default = [ "foot.desktop" ];
      };
    };
}
