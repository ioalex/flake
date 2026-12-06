{ den, ... }:
let
  inherit (den.aspects)
    boot
    hardware
    security
    networking
    desktop
    services
    theme
    profiles
    ;
in
{
  den.aspects.profiles.hosts.workstation = {
    includes = [
      hardware.audio
      hardware.autoConfig
      security.keyring
      security.polkit
      networking.networkManager

      boot.splash

      desktop.session
      desktop.greeter

      theme.stylix
      theme.colours
      theme.fonts
    ];

    provides.to-users.includes = [
      profiles.users.desktop
      services.udiskie
      services.mpd
    ];
  };
}
