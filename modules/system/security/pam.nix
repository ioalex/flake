{
  den.aspects.security.pam = {
    nixos =
      { config, lib, ... }:
      {
        security.pam.services.greetd.enableGnomeKeyring = lib.mkIf config.services.greetd.enable true;
      };

    darwin.security.pam.services.sudo_local = {
      touchIdAuth = true;
      reattach = true;
    };
  };
}
