{ inputs, ... }: {
  flake-file.inputs.nix-index-database = {
    url = "github:nix-community/nix-index-database";
    inputs.nixpkgs.follows = "nixpkgs";
  };

  den.aspects.cli.nixIndex.homeManager = { config, pkgs, ... }: {
    imports = [ inputs.nix-index-database.homeModules.default ];

    programs.nix-index-database.comma.enable = true;

    programs.nix-index = {
      enable = true;
      enableZshIntegration = false;
      enableBashIntegration = false;
    };

    xdg.dataFile."nix-index/command-not-found.sh".source =
      pkgs.runCommand "nix-index-command-not-found.sh" { }
        ''
          substitute ${config.programs.nix-index.package}/etc/profile.d/command-not-found.sh $out \
            --replace-fail 'grep -c' 'command grep -c'
        '';
  };
}
