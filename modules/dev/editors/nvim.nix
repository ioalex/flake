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
        home = {
          packages = [ inputs.neovim-nightly-overlay.packages.${pkgs.stdenv.hostPlatform.system}.default ];

          sessionVariables = {
            EDITOR = "nvim";
            VISUAL = "nvim";
          };

          # bootstrap lazy.nvim plugins on every switch, pin to lazy-lock and build plugins
          activation.nvimPlugins =
            let
              # run every plugin's build hook and wait for the ensure-installed treesitter parsers
              buildScript = pkgs.writeText "nvim-bootstrap-build.lua" ''
                local names = {}
                for name, plugin in pairs(require("lazy.core.config").plugins) do
                  if plugin.build then
                    table.insert(names, name)
                  end
                end
                require("lazy").build({ wait = true, plugins = names })
                require("nvim-treesitter").install(Config.ts_parsers_ensure_install):wait(600000)
              '';
              nvim = lib.getExe inputs.neovim-nightly-overlay.packages.${pkgs.stdenv.hostPlatform.system}.default;
            in
            lib.hm.dag.entryAfter [ "linkGeneration" ] ''
              export PATH="${
                lib.makeBinPath [
                  pkgs.git
                  pkgs.gcc
                  pkgs.gnumake
                  pkgs.curl
                  pkgs.gnutar
                  pkgs.gzip
                  pkgs.jq
                  pkgs.tree-sitter
                ]
              }:$PATH"
              # only when a plugin in lazy-lock.json isn't installed yet
              lock="${config.xdg.configHome}/nvim/lazy-lock.json"
              lazydir="${config.xdg.dataHome}/nvim/lazy"
              missing=0
              for p in $(jq -r 'keys[]' "$lock" 2>/dev/null); do
                [ -d "$lazydir/$p" ] || { missing=1; break; }
              done
              if [ "$missing" = 1 ]; then
                # NVIM_BOOTSTRAP makes lazy install missing plugins at startup, before any init/config
                NVIM_BOOTSTRAP=1 run ${nvim} --headless "+Lazy! restore" +qa || true
                run ${nvim} --headless "+luafile ${buildScript}" +qa || true
              fi
            '';
        };

        xdg = {
          configFile = {
            nvim = config.dots.live "modules/dev/editors/_nvim";
          };
        };
      };

    homeLinux = { pkgs, ... }: {
      home.packages = [
        pkgs.gcc
        pkgs.gnumake
        # pkgs.unzip
      ];

      xdg.desktopEntries.nvim = {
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

    provides.to-hosts.nixos.programs.nix-ld.enable = true;
  };
}
