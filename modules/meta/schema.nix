{ den, lib, ... }:
let
  inherit (lib) mkOption types;
in
{
  den = {
    reservedKeys = [ "settings" ];

    schema = {
      host = {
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

      user = {
        isStrict = true;

        imports = [
          {
            options = {
              fullName = mkOption {
                type = types.nullOr types.nonEmptyStr;
                default = null;
                description = "Full name, used for the git author name.";
              };

              email = mkOption {
                type = types.nullOr types.nonEmptyStr;
                default = null;
                description = "Email address, used for the git author email.";
              };

              signingKey = mkOption {
                type = types.nullOr types.nonEmptyStr;
                default = null;
                description = "PGP key ID used as the gpg default key and for git commit signing.";
              };

              githubUsername = mkOption {
                type = types.nullOr types.nonEmptyStr;
                default = null;
                description = "GitHub username, used for git's github.user.";
              };
            };
          }
        ];
      };

      # Shared by hosts, users (and homes): declared once.
      conf.options.ageKey = mkOption {
        type = types.nullOr (types.strMatching "age1[a-z0-9]{58}");
        default = null;
        description = "age public key: for a host, ssh-to-age of its SSH host key; for a user, ssh-to-age of their SSH key. Hosts and users that set it get a sops rule for their own secrets; users also join the sops rules of each host they are on.";
      };
    };
  };
}
