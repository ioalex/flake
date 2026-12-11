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

    files.file.".editorconfig".text = ''
      root = true

      [*]
      charset = utf-8
      end_of_line = lf
      insert_final_newline = true
      trim_trailing_whitespace = true
      indent_style = space
      indent_size = 2

      [*.{kdl,py}]
      indent_size = 4

      # Aligned continuation lines, so only the style is checked, not the width.
      [{justfile,*.md,*.el,*.conf}]
      indent_size = unset

      # Shell functions mix 2 and 4 spaces (and one-space bodies).
      [modules/cli/shell/_shell/functions/*]
      indent_size = unset

      # Compiled Neovim spell file, not text.
      [*.spl]
      charset = unset
      end_of_line = unset
      insert_final_newline = unset
      trim_trailing_whitespace = unset
      indent_style = unset
      indent_size = unset

      # Existing tab-indented lines, left as written.
      [{modules/cli/shell/_zsh/extras/misc/yazi.zsh,modules/gui/programs/automation/_hammerspoon/binds.lua,modules/gui/desktop/wayland/niri/_niri/config.kdl}]
      indent_style = unset
      indent_size = unset

      # Trailing spaces inside prompt text.
      [modules/gui/programs/automation/_espanso/match/gpt-prompts/marketing.yml]
      trim_trailing_whitespace = false
    '';
  };
}
