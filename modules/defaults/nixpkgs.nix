{
  flake-file = {
    inputs = {
      # default for hosts that do not set their own `instantiate`
      nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
      nixpkgs-nixos.url = "github:NixOS/nixpkgs/nixos-unstable";
      nixpkgs-darwin.url = "github:NixOS/nixpkgs/nixpkgs-26.11";
    };
  };

  den.aspects.defaults.nixpkgs = {
    os.nixpkgs.config = {
      allowUnfree = false;
      allowBroken = false;
      allowUnsupportedSystem = false;
      permittedInsecurePackages = [ ];
    };
  };
}
