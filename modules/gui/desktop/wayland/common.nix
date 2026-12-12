{
  den.aspects.gui.waylandCommon = {
    homeManager = { pkgs, ... }: {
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
    };

    homeLinux = { config, ... }: {
      gtk.gtk3.bookmarks = [
        "file://${config.dots.root} den"
        "file://${config.dots.dirs.sync} Sync"
        "file://${config.home.homeDirectory}/pCloudDrive pCloudDrive"
        "file://${config.home.homeDirectory}/pCloudDrive/Media Media"
        "file://${config.dots.dirs.projects} Projects"
      ];
    };
  };
}
