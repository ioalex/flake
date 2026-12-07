{
  den.aspects.networking = {
    tailscale = {
      nixos = { lib, ... }: {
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

  den.aspects.networking.tailscaleExitNode.nixos = { pkgs, ... }: {
    services.tailscale = {
      useRoutingFeatures = "both";
      extraSetFlags = [ "--advertise-exit-node" ];
    };

    # https://tailscale.com/kb/1320/performance-best-practices
    networking.networkmanager.dispatcherScripts = [
      {
        type = "basic";
        source = pkgs.writeShellScript "tailscale-udp-gro" ''
          iface="$1"
          action="$2"
          [ "$action" = up ] || exit 0
          [ -e "/sys/class/net/$iface/device" ] || exit 0
          ${pkgs.ethtool}/bin/ethtool -K "$iface" rx-udp-gro-forwarding on rx-gro-list off || true
          exit 0
        '';
      }
    ];
  };
}
