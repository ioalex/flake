{ config, den, ... }:
let
  inherit (config) vars;
in
{
  den.aspects.cli.zsh = {
    includes = [ den.aspects.cli.shell ];

    homeManager = { config, lib, ... }: {
      programs.zsh.enable = lib.mkForce false;

      home.file.".zshenv".text = ''
        # vim:ft=zsh
        # shellcheck shell=bash
        # shellcheck disable=SC2034

        # Disable system-wide zshrc from running compinit (Debian/Ubuntu);
        skip_global_compinit=1

        # Prefer vars.locale; leave other LC_* to the system.
        export LANG=${vars.locale}

        # Set default Z-Shell startup files directory
        export ZDOTDIR="''${XDG_CONFIG_HOME:="$HOME/.config"}/zsh"

        # Home Manager session variables (store path; works standalone too).
        . "${config.home.sessionVariablesPackage}/etc/profile.d/hm-session-vars.sh"

        # Helper
        _has() { command -v "$1" &>/dev/null; }

        # Set Terminal
        for _term in foot st ghostty wezterm kitty alacritty; do
          _has "$_term" && export TERMINAL=$_term && break
        done
        unset _term

        # Set Pager
        export LESSCHARSET=utf-8
        if _has bat; then
          export PAGER=bat MANPAGER="sh -c 'col -bx | bat -l man -p'"
        elif _has less; then
          export PAGER=less READNULLCMD=less
          _has nvim && export MANPAGER="nvim -c 'set ft=man' -" || export MANPAGER=less
        fi

        [[ -t 0 ]] && export GPG_TTY=$TTY

        # shellcheck disable=SC1090
        _source() { [[ -f $1 ]] && source "$1"; }

        _source "$HOME/.local/share/bob/env/env.sh"
        _source "$HOME/Library/Application Support/godotenv/env"

        unset -f _has _source
      '';

      xdg.configFile.zsh = config.dots.live "modules/cli/shell/_zsh";
    };

    # zinit runs compinit once (zicompinit) - skip the extra system-wide one
    provides.to-hosts = {
      nixos.programs.zsh.enableGlobalCompInit = false;

      # login shell is /run/current-system/sw/bin/zsh on macos
      darwin.programs.zsh = {
        enable = true;
        enableGlobalCompInit = false;
      };
    };
  };
}
