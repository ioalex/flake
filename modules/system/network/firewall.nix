{
  den.aspects.networking.firewall = {
    nixos =
      { lib, ... }:
      {
        networking.firewall = {
          enable = true;
          checkReversePath = "loose";
          logRefusedConnections = false;
        };
        networking.nftables.enable = lib.mkDefault false;
      };

    darwin.networking.applicationFirewall = {
      enable = true;
      allowSigned = true;
      allowSignedApp = true;
      enableStealthMode = true;
    };
  };
}
