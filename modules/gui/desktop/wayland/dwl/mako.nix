let
  target = "dwl-session.target";
in
{
  den.aspects.gui.mako.homeManager =
    { config, lib, ... }:
    {
      services.mako = {
        enable = true;
        settings = {
          font = "JetBrainsMono Nerd Font Mono 12";
          sort = "-time";
          layer = "overlay";
          anchor = "top-right";
          text-color = "#d5c4a1";
          background-color = "#303030";
          width = 340;
          height = 100;
          margin = 6;
          outer-margin = 13;
          padding = "10,14";
          border-size = 3;
          border-radius = 0;
          border-color = "#d5c4a1";
          icons = 1;
          max-icon-size = 32;
          ignore-timeout = 1;
          default-timeout = 4000;
          progress-color = "over #d5c4a1";
          "urgency=high" = {
            border-color = "#fb4934";
            default-timeout = 0;
          };
        };
      };

      systemd.user.services.mako = {
        Unit = {
          Description = "Lightweight Wayland notification daemon";
          PartOf = [ target ];
          After = [ target ];
          Requisite = [ target ];
        };
        Service = {
          Type = "dbus";
          BusName = "org.freedesktop.Notifications";
          ExecStart = lib.getExe' config.services.mako.package "mako";
          ExecReload = "${lib.getExe' config.services.mako.package "makoctl"} reload";
          Restart = "on-failure";
        };
        Install.WantedBy = [ target ];
      };
    };
}
