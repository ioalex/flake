{
  den.aspects.gui.ghostty.homeManager = { pkgs, ... }: {
    programs.ghostty = {
      enable = true;
      package = pkgs.ghostty-bin;
      settings = {
        term = "xterm-256color";
        font-size = 17;
        font-family = "JetBrainsMono Nerd Font Mono";
        font-thicken = true;
        background-opacity = 0.8;
        background-blur-radius = 10;
        cursor-style = "block";
        cursor-style-blink = false;
        cursor-invert-fg-bg = true;
        mouse-hide-while-typing = true;
        window-padding-x = "15,15";
        window-padding-y = "15,0";
        window-padding-balance = true;
        window-decoration = false;
        window-new-tab-position = "end";
        confirm-close-surface = false;
        macos-titlebar-style = "hidden";
        macos-option-as-alt = true;
        quick-terminal-position = "center";
        quick-terminal-autohide = true;
        shell-integration = "detect";
        clipboard-read = "allow";
        clipboard-write = "allow";
        keybind = [
          "global:opt+grave_accent=toggle_quick_terminal"
          "super+enter>f=toggle_fullscreen"
          "super+enter>d=close_surface"
          "super+enter>n=new_window"
        ];
        theme = "dark:Gruvbox Dark,light:Gruvbox Light";
      };
    };
  };
}
