{
  den.aspects.cli.yazi.homeManager =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      linux = pkgs.stdenv.hostPlatform.isLinux;
    in
    {
      programs.yazi = {
        enable = true;
        extraPackages =
          (with pkgs; [
            resvg
            imagemagick
            poppler
          ])
          ++ lib.optionals linux [ pkgs.ueberzugpp ];
        flavors = {
          gruvbox-material = pkgs.fetchFromGitHub {
            owner = "matt-dong-123";
            repo = "gruvbox-material.yazi";
            rev = "e0fd2d8";
            hash = "sha256-mfIdFIe++jRDbTQBcLlpAq91JzmgL2SvqPxkYuCnKdQ=";
          };
        };
        keymap = {
          mgr.prepend_keymap = [
            {
              on = [ "z" ];
              run = "plugin zoxide";
              desc = "zoxide smarter cd";
            }
            {
              on = [ "F" ];
              run = "plugin fzf";
              desc = "Fuzzy find file";
            }
            {
              on = [
                "f"
                "r"
              ];
              run = "plugin fr rg";
              desc = "Search file by content (rg)";
            }
            {
              on = [
                "f"
                "a"
              ];
              run = "plugin fr rga";
              desc = "Search file by content (rga)";
            }
            {
              on = [ "l" ];
              run = "plugin smart-enter";
              desc = "Enter the child directory, or open the file";
            }
            {
              on = [ "L" ];
              run = "shell 'codium \"$@\"' --orphan";
              desc = "Open in VSCodium";
            }
            {
              on = [ "S" ];
              run = "shell 'sudoedit \"$@\"' --block";
              desc = "Sudoedit";
            }
            {
              on = [
                "g"
                "d"
              ];
              run = "cd ${config.home.homeDirectory}/dots";
              desc = "Dotfiles";
            }
            {
              on = [
                "g"
                "c"
              ];
              run = "cd ${config.home.homeDirectory}/.config";
              desc = "Config";
            }
            {
              on = [
                "g"
                "s"
              ];
              run = "cd ${config.home.homeDirectory}/.local/scripts";
              desc = "Scripts";
            }
            {
              on = [
                "g"
                "v"
              ];
              run = "cd ${config.home.homeDirectory}/.config/nvim";
              desc = "Neovim Config";
            }
            {
              on = [
                "g"
                "p"
              ];
              run = "cd ${config.home.homeDirectory}/Projects";
              desc = "Projects";
            }
            {
              on = [
                "g"
                "t"
              ];
              run = "cd /tmp";
              desc = "System tmp";
            }
            {
              on = [
                "g"
                "/"
              ];
              run = "cd /";
              desc = "System root";
            }
          ]
          ++ lib.optionals linux [
            {
              on = [
                "R"
                "b"
              ];
              run = "plugin recycle-bin";
              desc = "Open recycle-bin menu";
            }
          ];
          input.prepend_keymap = [
            {
              on = [ "<Esc>" ];
              run = "close";
              desc = "Cancel input";
            }
          ];
        };
        plugins = {
          piper = pkgs.yaziPlugins.piper;
          smart-enter = pkgs.yaziPlugins.smart-enter;
          fr = pkgs.fetchFromGitHub {
            owner = "lpnh";
            repo = "fr.yazi";
            rev = "aa88cd4";
            hash = "sha256-3D1mIQpEDik0ppPQo+/NIhCxEu/XEnJMJ0HiAFxlOE4=";
          };
        }
        // lib.optionalAttrs linux { recycle-bin = pkgs.yaziPlugins.recycle-bin; };
        initLua = lib.mkIf linux ''
          require("recycle-bin"):setup()
        '';
        settings = {
          mgr = {
            title_format = "yazi: {cmd}";
            ratio = [
              1
              2
              3
            ];
            sort_by = "natural";
            sort_sensitive = true;
            sort_reverse = false;
            sort_dir_first = true;
            linemode = "size";
            show_hidden = true;
            show_symlink = true;
            scrolloff = 5;
          };
          preview = {
            tab_size = 2;
            max_width = 1200;
            max_height = 1800;
            cache_dir = "";
            image_delay = 30;
            image_filter = "triangle";
            image_quality = 75;
            ueberzug_scale = 1;
            ueberzug_offset = [
              0
              0
              0
              0
            ];
          };
          opener = {
            play = [
              {
                run = "mpv %s";
                orphan = true;
                for = "unix";
              }
              {
                run = ''"C:\Program Files\mpv.exe" %s'';
                orphan = true;
                for = "windows";
              }
            ];
            edit = [
              {
                run = ''$EDITOR "$@"'';
                block = true;
                for = "unix";
              }
              {
                run = ''$CODEEDITOR "$@"'';
                block = true;
                for = "unix";
              }
              {
                run = ''$CODEEDITOR "%*"'';
                orphan = true;
                for = "windows";
              }
            ];
            open = [
              {
                run = ''xdg-open "$@"'';
                desc = "open";
                for = "linux";
              }
              {
                run = ''open "$@"'';
                desc = "open";
                for = "macos";
              }
              {
                run = ''start "%1"'';
                orphan = true;
                desc = "open";
                for = "windows";
              }
            ];
          };
          open = {
            rules = [
              {
                mime = "text/*";
                use = "edit";
              }
              {
                mime = "video/*";
                use = "play";
              }
              {
                url = "*.html";
                use = [
                  "open"
                  "edit"
                ];
              }
            ];
          };
          plugin = {
            prepend_previewers = [
              {
                url = "*.tar*";
                run = ''piper --format=url -- tar tf "$1"'';
              }
              {
                url = "*.csv";
                run = ''piper -- bat -p --color=always "$1"'';
              }
              {
                url = "*.md";
                run = ''piper -- CLICOLOR_FORCE=1 glow -w=$w -s=dark "$1"'';
              }
              {
                mime = "application/sqlite3";
                run = ''piper -- sqlite3 "$1" ".schema --indent"'';
              }
            ];
          };
          tasks = {
            micro_workers = 10;
            macro_workers = 25;
            bizarre_retry = 5;
            image_alloc = 536870912;
            image_bound = [
              0
              0
            ];
            suppress_preload = false;
          };
        };
        theme = {
          flavor = {
            dark = "gruvbox-material";
          };
        };
      };
    };
}
