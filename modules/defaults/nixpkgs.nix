{
  flake-file = {
    inputs = {
      nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
      nixpkgs-darwin.url = "github:NixOS/nixpkgs/nixpkgs-26.05-darwin";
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
