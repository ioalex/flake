{
  den.aspects.gui.fuzzel.homeManager =
    { config, lib, ... }:
    {
      programs.fuzzel = {
        enable = true;
        settings = {
          main = {
            font = "JetBrainsMono Nerd Font Mono:size=13";
            terminal = lib.getExe config.programs.foot.package;
            use-bold = "yes";
            placeholder = ". ";
            lines = 4;
            minimal-lines = "yes";
            horizontal-pad = 10;
            vertical-pad = 10;
          };
          colors = {
            background = "32302fff";
            text = "ffffd7ff";
            match = "d5c5a1ff";
            selection = "3c3836ff";
            selection-text = "d5c5a1ff";
            selection-match = "e78a4eff";
            border = "d5c5a1ff";
          };
          border = {
            width = 3;
            radius = 0;
          };
        };
      };
    };
}
