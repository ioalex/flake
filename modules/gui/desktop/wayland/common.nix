{
  den.aspects.gui.waylandCommon.homeManager =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    {
      home.packages = with pkgs; [
        wl-clipboard
        grim
        slurp
        hyprpicker
        wlopm
        wlr-randr
        wev
        libnotify
      ];

      systemd.user.tmpfiles.rules = [
        "d %h/Pictures/Screenshots 0755 - - -"
        "d %h/Pictures/Wallpapers 0755 - - -"
      ];

      gtk.gtk3.bookmarks = lib.mkIf pkgs.stdenv.hostPlatform.isLinux [
        "file://${config.home.homeDirectory}/Sync/den den"
        "file://${config.home.homeDirectory}/Sync Sync"
        "file://${config.home.homeDirectory}/pCloudDrive pCloudDrive"
        "file://${config.home.homeDirectory}/pCloudDrive/Media Media"
        "file://${config.home.homeDirectory}/Projects Projects"
      ];
    };
}
