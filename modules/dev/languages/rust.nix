{
  den.aspects.dev.rust.homeManager =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      cargoHome = "${config.xdg.dataHome}/cargo";
      rustupHome = "${config.xdg.dataHome}/rustup";
    in
    {
      home.packages = with pkgs; [
        rustup
        cargo-binstall
        cargo-update
      ];

      home.sessionVariables = {
        RUSTUP_HOME = rustupHome;
        CARGO_HOME = cargoHome;
      };

      home.sessionPath = [ "${cargoHome}/bin" ];

      # install the stable toolchain once, if no default is set yet - never fails the switch
      home.activation.rustupDefault = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
        export RUSTUP_HOME="${rustupHome}" CARGO_HOME="${cargoHome}"
        if ! ${pkgs.rustup}/bin/rustup default >/dev/null 2>&1; then
          run ${pkgs.rustup}/bin/rustup default stable \
            || warnEcho "rustup: couldn't install stable (offline?), run 'rustup default stable' later"
        fi
      '';
    };
}
