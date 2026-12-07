{ inputs, ... }: {
  flake-file.inputs.stylix = {
    url = "github:nix-community/stylix";
    inputs.nixpkgs.follows = "nixpkgs";
    inputs.systems.follows = "systems";
  };

  den.aspects.theme.stylix = {
    os.stylix = {
      enable = true;
      autoEnable = false;
      enableReleaseChecks = false;
    };

    nixos = {
      imports = [ inputs.stylix.nixosModules.stylix ];
      stylix.targets = {
        console.enable = true;
        plymouth.enable = false; # boot.splash uses the text "details" theme for now
      };
      home-manager.sharedModules = [ { stylix.targets.gtk.enable = true; } ];
    };

    darwin = {
      imports = [ inputs.stylix.darwinModules.stylix ];
      stylix.homeManagerIntegration.autoImport = false;
    };
  };
}
