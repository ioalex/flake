{ inputs, ... }: {
  flake-file.inputs.stylix = {
    url = "github:nix-community/stylix";
    inputs.nixpkgs.follows = "nixpkgs";
    inputs.systems.follows = "systems";
  };

  den.aspects.theme.stylix = {
    nixos = {
      imports = [ inputs.stylix.nixosModules.stylix ];
      stylix = {
        enable = true;
        autoEnable = false;
      };
      stylix.targets = {
        console.enable = true;
        plymouth.enable = true; # replaces boot.splash's "bgrt" default
      };
      home-manager.sharedModules = [ { stylix.targets.gtk.enable = true; } ];
    };

    darwin = {
      imports = [ inputs.stylix.darwinModules.stylix ];
      stylix = {
        enable = true;
        autoEnable = false;
        homeManagerIntegration.autoImport = false;
        enableReleaseChecks = false;
      };
    };
  };
}
