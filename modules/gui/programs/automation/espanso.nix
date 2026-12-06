{
  den.aspects.gui.espanso = {
    # Linux: the NixOS module owns the user unit and the
    # cap_dac_override wrapper. HM must stay off there or both
    # units would be named espanso. uinput loads /dev/uinput;
    # the wrapper covers permissions.
    provides.to-hosts.nixos =
      { pkgs, ... }:
      {
        services.espanso = {
          enable = true;
          package = pkgs.espanso-wayland;
        };
        hardware.uinput.enable = true;
      };

    homeManager =
      {
        config,
        lib,
        pkgs,
        ...
      }:
      {
        services.espanso = lib.mkIf pkgs.stdenv.hostPlatform.isDarwin {
          enable = true;
          package = pkgs.espanso;
          matches = lib.mkForce { };
          configs = lib.mkForce { };
        };

        xdg.configFile.espanso = config.dots.link {
          path = "modules/gui/programs/automation/_espanso";
        };
      };
  };
}
