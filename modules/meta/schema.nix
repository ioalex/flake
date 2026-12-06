{ den, lib, ... }:
let
  inherit (lib) mkOption types;
in
{
  den = {
    reservedKeys = [ "settings" ];

    schema.host = {
      isStrict = true;

      imports = [
        {
          options = {
            settings = mkOption {
              type = import ./_settings-type.nix { inherit den lib; };
              default = { };
              description = "Per-aspect typed settings, declared by each aspect's `settings` key.";
            };

            syncthingId = mkOption {
              type = types.nullOr (types.strMatching "[A-Z0-9]{7}(-[A-Z0-9]{7}){7}");
              default = null;
              description = "Syncthing device ID of this host; hosts that set it become sync peers.";
            };
          };
        }
      ];
    };
  };
}
