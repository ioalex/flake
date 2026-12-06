let
  target = "dwl-session.target";
in
{
  den.aspects.gui.cliphist.homeManager = {
    services.cliphist = {
      enable = true;
      allowImages = true;
      extraOptions = [
        "-max-items"
        "500"
        "-preview-width"
        "35"
        "-min-store-length"
        "5"
        "-max-dedupe-search"
        "100"
      ];
      systemdTargets = [ target ];
    };

    systemd.user.services = {
      cliphist.Unit.Requisite = [ target ];
      cliphist-images.Unit.Requisite = [ target ];
    };
  };
}
