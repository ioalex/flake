{
  den.aspects.security.keyring.nixos =
    { pkgs, ... }:
    {
      services.gnome.gnome-keyring.enable = true;
      services.dbus.packages = [ pkgs.gcr_4 ]; # gcr prompter for keyring unlock dialogs
    };
}
