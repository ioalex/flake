{
  den.aspects.hardware.fingerprint.nixos = {
    services.fprintd.enable = true;
    preservation.preserveAt."/persist".directories = [
      {
        directory = "/var/lib/fprint";
        mode = "0700";
      }
    ];

    # fingerprint login at the greeter skips the password, gnome-keyring doesn't unlock.
    security.pam.services.greetd.fprintAuth = false;
  };
}
