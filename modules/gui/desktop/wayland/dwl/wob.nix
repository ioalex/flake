{ lib, ... }:
let
  target = "dwl-session.target";
in
{
  den.aspects.gui.wob.homeManager = {
    services.wob = {
      enable = true;
      settings."" = {
        timeout = 2000;
        bar_color = "D5C4A1";
        background_color = "282828CC";
        border_color = "504945";
      };
      systemd = true;
    };

    systemd.user.services.wob = {
      Unit = {
        PartOf = lib.mkForce [ target ];
        After = lib.mkForce [ target ];
        Requisite = [ target ];
      };
      Install.WantedBy = lib.mkForce [ target ];
    };
  };
}
