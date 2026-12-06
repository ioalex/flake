{
  den.aspects.networking = {
    tailscale = {
      nixos =
        { lib, ... }:
        {
          services.tailscale = {
            enable = true;
            openFirewall = true;
            useRoutingFeatures = lib.mkDefault "client";
          };
          networking.firewall = {
            trustedInterfaces = [ "tailscale0" ];
            checkReversePath = "loose";
          };
          preservation.preserveAt."/persist".directories = [
            {
              directory = "/var/lib/tailscale";
              mode = "0700";
            }
          ];
        };
      darwin.homebrew.casks = [ "tailscale-app" ];
    };
  };

  den.aspects.networking.tailscaleExitNode.nixos = {
    services.tailscale = {
      useRoutingFeatures = "both";
      extraSetFlags = [ "--advertise-exit-node" ];
    };
  };
}
