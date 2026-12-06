{ den, ... }: {
  den.aspects.cli.bash = {
    includes = [ den.aspects.cli.shell ];

    homeManager =
      {
        config,
        lib,
        pkgs,
        ...
      }:
      {
        home.packages = [ pkgs.bashInteractive ];

        home.file = {
          ".bash_profile".text = ''
            # shellcheck shell=bash
            . "${config.home.sessionVariablesPackage}/etc/profile.d/hm-session-vars.sh"

            for file in "''${XDG_CONFIG_HOME:-$HOME/.config}"/shell/*.env; do
              # shellcheck source=/dev/null
              [[ -f "$file" ]] && source "$file"
            done
            unset file
            _DEN_SHELL_ENV=1
            # shellcheck disable=SC1090
            [[ -f ~/.config/bash/bashrc ]] && . ~/.config/bash/bashrc
          '';

          ".bashrc".text = ''
            # shellcheck shell=bash
            . "${config.home.sessionVariablesPackage}/etc/profile.d/hm-session-vars.sh"

            # shellcheck disable=SC1090
            [[ $- == *i* && -f ~/.config/bash/bashrc ]] && . ~/.config/bash/bashrc
          '';

          ".bash_sessions_disable" = lib.mkIf pkgs.stdenv.hostPlatform.isDarwin {
            text = ''
              # Stops Apple's Terminal from creating Resume sessions
              # (see /etc/bashrc_Apple_Terminal).
            '';
          };

          ".hushlogin" = lib.mkIf pkgs.stdenv.hostPlatform.isDarwin {
            text = ''
              # Its presence silences the login banner (copyright, last login, MOTD).
              # See `man login`.
            '';
          };
        };

        xdg.configFile.bash = config.dots.live "modules/cli/shell/_bash";
      };
  };
}
