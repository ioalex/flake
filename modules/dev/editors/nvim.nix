{ inputs, ... }: {
  flake-file.inputs.neovim-nightly-overlay = {
    url = "github:nix-community/neovim-nightly-overlay";
    inputs.nixpkgs.autoFollow = false;
  };

  den.aspects.dev.nvim = {
    homeManager =
      {
        config,
        lib,
        pkgs,
        ...
      }:
      {
        home.packages = [
          inputs.neovim-nightly-overlay.packages.${pkgs.stdenv.hostPlatform.system}.default
        ];

        home.sessionVariables = {
          EDITOR = "nvim";
          VISUAL = "nvim";
        };

        xdg = {
          configFile = {
            nvim = config.dots.live "modules/dev/editors/_nvim";
          };

          desktopEntries.nvim = lib.mkIf pkgs.stdenv.hostPlatform.isLinux {
            name = "Neovim";
            genericName = "Text Editor";
            exec = "foot -e nvim %F";
            terminal = false;
            mimeType = [ "text/plain" ];
            categories = [
              "Utility"
              "TextEditor"
            ];
          };
        };
      };

    provides.to-hosts.nixos.programs.nix-ld.enable = true;
  };
}
