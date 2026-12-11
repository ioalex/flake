{ lib, ... }: {
  den.aspects.networking.avahi = {
    settings.interface = lib.mkOption {
      type = lib.types.nullOr lib.types.str;
      default = null;
      example = "eno1";
      description = ''
        Interface avahi is restricted to (allow-interfaces) and where UDP 5353
        is opened. null leaves avahi unrestricted and opens nothing.
      '';
    };

    nixos =
      { host, ... }:
      let
        inherit (host.settings.networking.avahi) interface;
      in
      {
        services.avahi = {
          enable = true;
          nssmdns4 = true;
          openFirewall = false; # 5353 is opened on `interface` only
          settings = {
            server = lib.optionalAttrs (interface != null) { "allow-interfaces" = [ interface ]; };
            publish = {
              "disable-publishing" = false;
              "publish-addresses" = true;
            };
          };
        };

        networking.firewall.interfaces = lib.optionalAttrs (interface != null) {
          ${interface}.allowedUDPPorts = [ 5353 ];
        };
      };
  };
}
