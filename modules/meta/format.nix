{ inputs, ... }: {
  flake-file.inputs = {
    treefmt = {
      url = "github:numtide/treefmt-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    pedantix = {
      url = "github:Swarsel/pedantix";
      inputs = {
        nixpkgs.follows = "nixpkgs";
        flake-parts.follows = "flake-parts";
        treefmt-nix.follows = "treefmt";
      };
    };
  };

  imports = [
    inputs.treefmt.flakeModule
    inputs.pedantix.flakeModules.default
  ];

  perSystem = { config, ... }: {
    treefmt = {
      projectRootFile = "flake.nix";
      programs = {
        deadnix = {
          enable = true;
          priority = 10;
        };
        statix = {
          enable = true;
          priority = 20;
        };
        nixf-diagnose = {
          enable = true;
          priority = 30;
        };
        pedantix = {
          enable = true;
          priority = 40;
          settings = {
            formatter = "off";
            attrs.sort = false;
            inherits.sort = true;
            lets.sort = true;
          };
        };
        keep-sorted = {
          enable = true;
          priority = 50;
        };
        nixfmt = {
          enable = true;
          strict = true;
          priority = 60;
        };

        # ruff.format = true;
        # stylua.enable = true;
        # yamllint.enable = true;
        prettier.enable = true;
        shellcheck.enable = true;
        # shfmt.enable = true;
        just.enable = true;
      };
      settings = {
        global = {
          on-unmatched = "info";
          excludes = [
            "*.lock"
            "vendor/**"
            "result"
            "flake.nix"
            # sops rewrites these itself; formatting them only causes churn
            "secrets/**/*.yaml"
          ];
        };
        formatter = {
          shellcheck.options = [
            "-s"
            "bash"
          ];
        };
      };
    };
    make-shells.default.inputsFrom = [ config.treefmt.build.devShell ];
  };
}
