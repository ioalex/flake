{
  den.aspects.documents.zathura.homeManager =
    { lib, pkgs, ... }:
    {
      config = lib.mkIf pkgs.stdenv.hostPlatform.isLinux {
        programs.zathura = {
          enable = true;
          options = {
            selection-clipboard = "clipboard";
            selection-notification = true;
            adjust-open = "best-fit";
            pages-per-row = 1;
            database = "sqlite";
            show-directories = true;
            show-recent = 0;
            abort-clear-search = true;
            incremental-search = true;
            scroll-page-aware = true;
            scroll-full-overlap = 0.01;
            scroll-step = 50;
            statusbar-h-padding = 0;
            statusbar-v-padding = 0;
            zoom-min = 10;
            guioptions = "";
            notification-error-bg = "#1d2021";
            notification-error-fg = "#fb4934";
            notification-warning-bg = "#1d2021";
            notification-warning-fg = "#fabd2f";
            notification-bg = "#1d2021";
            notification-fg = "#b8bb26";
            completion-bg = "#504945";
            completion-fg = "#ebdbb2";
            completion-group-bg = "#3c3836";
            completion-group-fg = "#928374";
            completion-highlight-bg = "#83a598";
            completion-highlight-fg = "#504945";
            index-bg = "#504945";
            index-fg = "#ebdbb2";
            index-active-bg = "#83a598";
            index-active-fg = "#504945";
            inputbar-bg = "#1d2021";
            inputbar-fg = "#ebdbb2";
            statusbar-bg = "#504945";
            statusbar-fg = "#ebdbb2";
            highlight-color = "#fabd2f";
            highlight-active-color = "#fe8019";
            default-bg = "#1d2021";
            default-fg = "#ebdbb2";
            render-loading = false;
            render-loading-bg = "#1d2021";
            render-loading-fg = "#ebdbb2";
            recolor = true;
            recolor-keephue = true;
            recolor-lightcolor = "#1d2021";
            recolor-darkcolor = "#ebdbb2";
            recolor-reverse-video = true;
          };
          mappings = {
            u = "scroll half-up";
            e = "scroll half-up";
            d = "scroll half-down";
            D = "toggle_page_mode";
            "[" = "zoom out";
            "]" = "zoom in";
            r = "reload";
            R = "rotate";
            p = "print";
            v = "toggle_statusbar";
            f = "toggle_fullscreen";
            "[fullscreen] f" = "toggle_fullscreen";
            "[fullscreen] d" = "scroll half-down";
            "[fullscreen] u" = "scroll half-up";
            C = ''feedkeys ":set recolor true<Return>"'';
            c = ''feedkeys ":set recolor false<Return>"'';
            "<C-r>" = ''feedkeys ":source<Return>"'';
          };
          extraConfig = ''
            unmap f
            map f toggle_fullscreen
          '';
        };
      };
    };
}
