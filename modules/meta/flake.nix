{ config, ... }:
let
  inherit (config) vars;
in
{
  flake-file = {
    description = "Alex's dendritic Nix configuration";

    nixConfig = {
      extra-substituters = vars.nix.caches.substituters;
      extra-trusted-public-keys = vars.nix.caches.trustedPublicKeys;
    };
  };
}
