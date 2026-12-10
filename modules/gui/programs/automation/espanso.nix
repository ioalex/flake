{
  den.aspects.gui.espanso = {
    brew.casks = [ "espanso" ];

    provides.to-hosts.nixos = { pkgs, ... }: {
      services.espanso = {
        enable = true;
        package = pkgs.espanso-wayland;
      };
      hardware.uinput.enable = true;
    };

    homeManager = { config, ... }: {
      xdg.configFile.espanso = config.dots.link { path = "modules/gui/programs/automation/_espanso"; };
    };

    homeDarwin = { lib, ... }: {
      home.activation.espansoRegister = lib.hm.dag.entryAfter [ "linkGeneration" ] ''
        espanso_bin=/Applications/Espanso.app/Contents/MacOS/espanso
        espanso_plist="$HOME/Library/LaunchAgents/com.federicoterzi.espanso.plist"
        if [[ ! -x "$espanso_bin" ]]; then
          verboseEcho "espanso: $espanso_bin not found, skipping service register"
        elif [[ -f "$espanso_plist" ]] && grep -qF "$espanso_bin" "$espanso_plist"; then
          verboseEcho "espanso: launch agent already registered"
        else
          run "$espanso_bin" service register \
            || echo "espanso: service register failed; run it by hand: $espanso_bin service register" >&2
        fi
      '';
    };
  };
}
