{ inputs, ... }: {
  imports = [ inputs.git-hooks.flakeModule ];

  flake-file.inputs = {
    git-hooks.url = "github:cachix/git-hooks.nix";
  };

  perSystem = { config, pkgs, ... }: {
    pre-commit = {
      check.enable = true;
      settings = {
        package = pkgs.prek;
        hooks = {
          treefmt = {
            enable = true;
            package = config.treefmt.build.wrapper;
          };
          trim-trailing-whitespace.enable = true;
          end-of-file-fixer.enable = true;
          check-added-large-files.enable = true;
          check-case-conflicts.enable = true;
          check-symlinks.enable = true;
          check-json.enable = true;
          check-toml.enable = true;
          check-yaml.enable = true;
          check-xml.enable = true;
          editorconfig-checker.enable = true;
          luacheck = {
            enable = true;
            args = [
              "--config"
              "modules/dev/editors/_nvim/.luacheckrc"
            ];
          };
          flake-checker.enable = true;
          commitizen.enable = true;
        };
      };
    };
    make-shells.default.inputsFrom = [ config.pre-commit.devShell ];
  };
}
