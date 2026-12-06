{
  den.aspects.networking.avahi.nixos = {
    services.avahi = {
      enable = true;
      nssmdns4 = true;
      openFirewall = false; # open 5353 on eno1 only
      settings = {
        server."allow-interfaces" = [ "eno1" ];
        publish = {
          "disable-publishing" = false;
          "publish-addresses" = true;
        };
      };
    };
    networking.firewall.interfaces.eno1.allowedUDPPorts = [ 5353 ];
  };
}
