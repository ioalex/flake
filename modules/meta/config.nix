{ lib, ... }:
let
  inherit (lib) mkOption types;
in
{
  options.vars = {
    username = mkOption {
      type = types.nonEmptyStr;
      default = "alex";
      description = "Default primary username.";
    };

    fullName = mkOption {
      type = types.nonEmptyStr;
      default = "Alex He";
      description = "Default full name.";
    };

    email = mkOption {
      type = types.nonEmptyStr;
      default = "alex@alexhe.io";
      description = "Default email address.";
    };

    signingKey = mkOption {
      type = types.nonEmptyStr;
      default = "33B01442F523270A";
      description = "Default PGP/GPG signing key.";
    };

    githubUsername = mkOption {
      type = types.nonEmptyStr;
      default = "ioalex";
      description = "Default GitHub username.";
    };

    domain = mkOption {
      type = types.nonEmptyStr;
      default = "notalex.org";
      description = "Primary domain for services and network configuration.";
    };

    tailnet = lib.mkOption {
      type = types.nonEmptyStr;
      default = "tailae0a1e.ts.net";
      description = "Tailscale tailnet domain suffix used to build host addresses.";
    };

    denDir = mkOption {
      type = types.nonEmptyStr;
      default = "Sync/den";
      description = "Path of the den checkout relative to the home directory.";
    };

    timezone = mkOption {
      type = types.nonEmptyStr;
      default = "Australia/Melbourne";
      description = "Default IANA timezone.";
    };

    locale = mkOption {
      type = types.nonEmptyStr;
      default = "en_AU.UTF-8";
      description = "Default system locale.";
    };

    ssh.port = mkOption {
      type = types.port;
      default = 22;
      description = "Default TCP port for OpenSSH server.";
    };

    stateVersion = mkOption {
      type = types.nonEmptyStr;
      default = "26.11";
      description = "Default shared compatibility stateVersion for NixOS and home-manager installations.";
    };

    nix.caches = {
      substituters = mkOption {
        type = types.listOf types.nonEmptyStr;
        default = [
          "https://nix-community.cachix.org"
          "https://cache.numtide.com"
          "https://noctalia.cachix.org"
        ];
        description = "Additional binary cache URLs used across the fleet.";
      };

      trustedPublicKeys = mkOption {
        type = types.listOf types.nonEmptyStr;
        default = [
          "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="
          "niks3.numtide.com-1:DTx8wZduET09hRmMtKdQDxNNthLQETkc/yaX7M4qK0g="
          "noctalia.cachix.org-1:pCOR47nnMEo5thcxNDtzWpOxNFQsBRglJzxWPp3dkU4="
        ];
        description = "Public signing keys used to verify binary cache contents.";
      };
    };
  };
}
