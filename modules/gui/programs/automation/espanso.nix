{
  den.aspects.gui.espanso = {
    provides.to-hosts.darwin.homebrew.casks = [ "espanso" ];

    provides.to-hosts.nixos = { pkgs, ... }: {
      services.espanso = {
        enable = true;
        package = pkgs.espanso-wayland;
      };
      hardware.uinput.enable = true;
    };

    homeManager =
      {
        config,
        lib,
        pkgs,
        ...
      }:
      {
        xdg.configFile.espanso = config.dots.link { path = "modules/gui/programs/automation/_espanso"; };

        home.activation.espansoRegister = lib.mkIf pkgs.stdenv.hostPlatform.isDarwin (
          lib.hm.dag.entryAfter [ "linkGeneration" ] ''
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
          ''
        );
      };
  };
}
