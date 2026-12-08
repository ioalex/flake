{ den, ... }: {
  den.aspects.services.pcloud = {
    includes = [ (den.batteries.unfree [ "pcloud" ]) ];

    provides.to-hosts.nixos.programs.fuse.enable = true;

    provides.to-hosts.darwin.homebrew.casks = [ "lyraphase/pcloud/pcloud-drive" ];

    homeManager = { lib, pkgs, ... }: {
      config = lib.mkIf pkgs.stdenv.hostPlatform.isLinux {
        # pcloud bundles its own lib/libnotify.so.4, which collides with pkgs.libnotify
        home.packages = [ (lib.lowPrio pkgs.pcloud) ];

        systemd.user.services.pcloud = {
          Unit = {
            Description = "pCloud Drive";
            After = [ "graphical-session.target" ];
            PartOf = [ "graphical-session.target" ];
          };
          Service = {
            # start in the tray instead of opening the window at login
            ExecStart = "${lib.getExe pkgs.pcloud} --minimized";
            Restart = "on-failure";
            RestartSec = 5;
          };
          Install.WantedBy = [ "graphical-session.target" ];
        };
      };
    };
  };
}
