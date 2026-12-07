{ inputs, ... }: {
  flake-file.inputs = {
    fast-nix-gc = {
      url = "github:Mic92/fast-nix-gc";
      inputs = {
        nixpkgs.follows = "nixpkgs";
        nix-darwin.follows = "darwin";
      };
    };
  };

  den.aspects.maintenance.fastNixGc.nixos = {
    imports = [ inputs.fast-nix-gc.nixosModules.default ];

    # disable the standard scheduled garbage collector.
    nix.gc.automatic = false;

    services.fast-nix-gc = {
      enable = true;
      automatic = true;
      dates = "weekly";
      deleteOlderThan = "30d";
      keepRecent = "1d";
    };
  };
}
