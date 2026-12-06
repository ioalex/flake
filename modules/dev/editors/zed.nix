{
  den.aspects.dev.zed = {
    homeManager =
      { lib, pkgs, ... }:
      {
        programs.zed-editor = {
          enable = true;
          package = if pkgs.stdenv.hostPlatform.isLinux then pkgs.zed-editor else null;

          extensions = [
            "nix"
            "toml"
            "dockerfile"
            "docker-compose"
            "make"
            "just"
          ];

          userSettings = {
            telemetry = {
              diagnostics = false;
              metrics = false;
            };

            vim_mode = true;
            relative_line_numbers = "enabled";
            vim.toggle_relative_line_numbers = true;
            cursor_blink = false;

            buffer_font_family = "JetBrainsMono Nerd Font Mono";
            buffer_font_size = 15;
            ui_font_family = "JetBrainsMono Nerd Font";
            ui_font_size = 15;

            theme = {
              mode = "system";
              dark = "Gruvbox Dark Hard";
              light = "Gruvbox Light Hard";
            };

            tab_size = 2;
            soft_wrap = "none";

            format_on_save = "on";
            inlay_hints.enabled = true;

            languages.Nix = {
              language_servers = [ "nil" ];
              formatter.external = {
                command = lib.getExe pkgs.nixfmt;
                arguments = [ "--strict" ];
              };
            };

            lsp.nil.binary.path = lib.getExe pkgs.nil;
          };
        };
      };

    provides.to-hosts.darwin.homebrew.casks = [ "zed" ];
  };
}
