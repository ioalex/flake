{ den, ... }:
let
  inherit (den.aspects)
    boot
    desktop
    hardware
    networking
    profiles
    security
    services
    theme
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
