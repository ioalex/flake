let
  target = "dwl-session.target";
in
{
  den.aspects.gui.wlsunset.homeManager = {
    services.wlsunset = {
      enable = true;
      latitude = -37.8;
      longitude = 144.9;
      temperature.day = 6500;
      temperature.night = 5000;
      systemdTarget = target;
    };
    systemd.user.services.wlsunset.Unit.Requisite = [ target ];
  };
}
