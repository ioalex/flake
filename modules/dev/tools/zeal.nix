{
  den.aspects.dev.zeal.homeManager =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      zealConf = pkgs.writeText "Zeal.conf" ''
        [General]
        check_for_update=true
        hide_on_close=false
        minimize_to_systray=false
        show_systray_icon=false
        start_minimized=false

        [content]
        custom_css_file=
        dark_mode=true
        default_fixed_font_size=13
        default_font_family=sans-serif
        default_font_size=16
        disable_ad=true
        fixed_font_family=JetBrainsMono Nerd Font
        highlight_on_navigate=true
        minimum_font_size=16
        sans_serif_font_family=Overpass
        serif_font_family=EB Garamond
        smooth_scrolling=true

        [docsets]
        path=${config.xdg.dataHome}/Zeal/Zeal/docsets

        [search]
        fuzzy_search_enabled=true

        [tabs]
        open_new_tab_after_active=false

        [ui]
        hide_menu_bar=false
      '';
    in
    {
      config = lib.mkIf pkgs.stdenv.hostPlatform.isLinux {
        home.packages = [ pkgs.zeal ];

        home.activation.zealConfig = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
          conf="${config.xdg.configHome}/Zeal/Zeal.conf"
          if [ ! -e "$conf" ]; then
            $DRY_RUN_CMD mkdir -p "$(dirname "$conf")"
            $DRY_RUN_CMD cp ${lib.escapeShellArg (toString zealConf)} "$conf"
            $DRY_RUN_CMD chmod u+w "$conf"
          fi
        '';
      };
    };
}
