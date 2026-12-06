{
  den.aspects.gui.imv.homeManager = {
    programs.imv = {
      enable = true;
      settings = {
        options = {
          background = "282828";
          overlay_font = "JetBrainsMono Nerd Font:12";
          overlay_text_color = "d5c4a1";
          overlay_background_color = "282828";
        };
        binds = {
          y = "exec wl-copy < \"$imv_current_file\"";
        };
      };
    };
  };
}
