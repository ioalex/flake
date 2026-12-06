{
  config,
  inputs,
  ...
}:
let
  inherit (config) vars;
in
{
  flake-file.inputs.determinate = {
    url = "https://flakehub.com/f/DeterminateSystems/determinate/3";
    inputs.nixpkgs.autoFollow = false;
  };

  den.aspects.macos.determinateNix.darwin = {
    imports = [
      inputs.determinate.darwinModules.default
    ];

    determinateNix = {
      enable = true;
      customSettings = {
        use-xdg-base-directories = true;
        warn-dirty = false;
        extra-substituters = vars.nix.caches.substituters;
        extra-trusted-substituters = vars.nix.caches.substituters;
        extra-trusted-public-keys = vars.nix.caches.trustedPublicKeys;
      };

      determinateNixd.garbageCollector.strategy = "automatic";
    };
  };
}
