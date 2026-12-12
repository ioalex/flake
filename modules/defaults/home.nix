{
  config,
  den,
  inputs,
  ...
}:
let
  denDir = config.vars.denDir;
in
{
  flake-file.inputs = {
    home-manager = {
      url = "github:nix-community/home-manager/master";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    home-manager-darwin = {
      url = "github:nix-community/home-manager/release-26.11";
      inputs.nixpkgs.follows = "nixpkgs-darwin";
    };
  };

  den.default.includes = [ den.aspects.defaults.hm ];

  den.aspects.defaults.hm = {
    os.home-manager = {
      useGlobalPkgs = true;
      useUserPackages = true;
      backupFileExtension = "hm-bak";
      overwriteBackup = true;
    };

    homeManager =
      { config, lib, ... }:
      let
        inherit (lib) mkOption types;
        link =
          {
            check ? true,
            force ? true,
            live ? (source == null),
            path ? null,
            source ? null,
          }:
          if live then
            if path == null then
              throw "dots.link: `path` (repo-relative string, e.g. modules/gui/...) is required when live = true"
            else
              # a live link to a path missing from the repo would dangle on disk
              assert lib.assertMsg (!check || builtins.pathExists (inputs.self + "/${path}"))
                "dots.link: `${path}` does not exist in the den repo (check the path, or `git add` a new file for git flake refs)";
              {
                source = config.lib.file.mkOutOfStoreSymlink "${root}/${path}";
                inherit force;
              }
          else if source == null then
            throw "dots.link: `source` (a Nix path, e.g. ./_nvim) is required when live = false"
          else
            { inherit force source; };
        root = "${config.home.homeDirectory}/${denDir}";
      in
      {
        options.dots = {
          root = mkOption {
            type = types.str;
            readOnly = true;
            description = "Absolute path of the den checkout (home directory plus `vars.denDir`).";
          };

          dirs = {
            projects = mkOption {
              type = types.str;
              readOnly = true;
              description = "Absolute path of ~/Projects.";
            };

            sync = mkOption {
              type = types.str;
              readOnly = true;
              description = "Absolute path of the ~/Sync Syncthing folder.";
            };
          };

          link = mkOption {
            type = types.raw;
            readOnly = true;
            description = ''
              Build an xdg.configFile / home.file value for a config tree in den.

              Live (default, no `source`): out-of-store symlink into the den
              checkout, so edits apply without a rebuild:

                xdg.configFile.espanso = config.dots.link {
                  path = "modules/gui/programs/automation/_espanso";
                };

              Store (`live = false`): copies into the Nix store. Pass `source` as
              a path literal next to the aspect, not a repo-relative string:

                xdg.configFile.espanso = config.dots.link {
                  source = ./_espanso;
                  live = false;
                };

              Shorthand: `config.dots.live "modules/..."`, `config.dots.store ./_dir`.
            '';
          };

          live = mkOption {
            type = types.raw;
            readOnly = true;
            description = "Shorthand for `dots.link { path = ...; live = true; }`.";
          };

          store = mkOption {
            type = types.raw;
            readOnly = true;
            description = "Shorthand for `dots.link { source = ...; live = false; }`.";
          };
        };

        config.dots = {
          inherit link root;

          dirs = {
            projects = "${config.home.homeDirectory}/Projects";
            sync = "${config.home.homeDirectory}/Sync";
          };

          live =
            path:
            link {
              inherit path;
              live = true;
            };
          store =
            source:
            link {
              inherit source;
              live = false;
            };
        };
      };
  };
}
