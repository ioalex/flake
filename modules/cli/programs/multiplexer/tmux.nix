{
  den.aspects.cli.tmux.homeManager =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    {
      home.packages = [
        pkgs.tmux
        pkgs.tmuxp
      ];

      xdg.configFile = {
        tmux = config.dots.live "modules/cli/programs/multiplexer/_tmux";
        tmuxp = config.dots.live "modules/cli/programs/multiplexer/_tmuxp";
      };

      # clone tpm and install tmux plugins headless on switch
      home.activation.tmuxPlugins = lib.hm.dag.entryAfter [ "linkGeneration" ] ''
        export PATH="${
          lib.makeBinPath [
            pkgs.bash
            pkgs.coreutils
            pkgs.git
            pkgs.gnugrep
            pkgs.gnused
            pkgs.tmux
          ]
        }:$PATH"
        export XDG_CONFIG_HOME="${config.xdg.configHome}"
        tpm="$XDG_CONFIG_HOME/tmux/plugins/tpm"
        # first run only, skip once tpm is cloned
        if [ ! -d "$tpm" ]; then
          run git clone --depth 1 https://github.com/tmux-plugins/tpm "$tpm" || true
          # tpm asks a running server for its plugin path, so start a throwaway one
          if [ -x "$tpm/bin/install_plugins" ]; then
            export TERM=xterm-256color
            sockdir="$(mktemp -d)"
            if tmux -S "$sockdir/tpm" new-session -d -s tpm-bootstrap; then
              TMUX="$sockdir/tpm,0,0" run "$tpm/bin/install_plugins" || true
              tmux -S "$sockdir/tpm" kill-server || true
            fi
            rm -rf "$sockdir"
          fi
        fi
      '';
    };
}
