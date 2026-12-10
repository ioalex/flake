{
  den.aspects.services.udiskie = {
    homeLinux = {
      services.udiskie = {
        enable = true;
        automount = true;
        notify = true;
        tray = "never";
      };
    };
  };
}
