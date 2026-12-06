{ config, inputs, ... }:
let
  inherit (config) vars;

  daemonSettings = {
    connect-timeout = 5;
    fallback = true;
    log-lines = 50;
    min-free = 128 * 1024 * 1024;
    max-free = 1024 * 1024 * 1024;
  };
in
{
  den.aspects.defaults.nix = {
    nixos = { pkgs, ... }: {
      nix = {
        package = pkgs.nix;

        settings = {
          experimental-features = [
            "nix-command"
            "flakes"
          ];

          warn-dirty = false;
          auto-optimise-store = true;
          use-xdg-base-directories = true;

          flake-registry = "";
          max-call-depth = 100000;

          inherit (daemonSettings)
            connect-timeout
            fallback
            log-lines
            max-free
            min-free
            ;

          extra-substituters = vars.nix.caches.substituters;
          extra-trusted-substituters = vars.nix.caches.substituters;
          extra-trusted-public-keys = vars.nix.caches.trustedPublicKeys;
        };

        registry.nixpkgs.flake = inputs.nixpkgs;

        nixPath = [ "nixpkgs=${inputs.nixpkgs}" ];
      };
    };

    darwin = {
      nix.enable = false;
      determinateNix.customSettings = daemonSettings;
    };
  };
}
