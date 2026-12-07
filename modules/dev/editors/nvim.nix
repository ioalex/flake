{
  den.aspects.dev.nvim = {
    homeManager =
      {
        config,
        lib,
        pkgs,
        ...
      }:
      {
        home.packages = [ pkgs.bob-nvim ];

        home.sessionVariables = {
          EDITOR = "nvim";
          VISUAL = "nvim";
        };

        xdg = {
          configFile = {
            "bob/config.json".source = (pkgs.formats.json { }).generate "bob-config.json" {
              enable_nightly_info = true;
              downloads_location = "${config.home.homeDirectory}/.local/share/bob/";
              installation_location = "${config.home.homeDirectory}/.local/share/neovim";
            };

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
