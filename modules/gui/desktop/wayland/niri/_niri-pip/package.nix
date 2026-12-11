{
  lib,
  niri-pip,
  rustPlatform,
}:

rustPlatform.buildRustPackage {
  pname = "niri-pip";
  # nvfetcher records the release tag (v0.3.2); Nix versions shouldn't start with "v".
  version = lib.removePrefix "v" niri-pip.version;

  inherit (niri-pip) src;
  cargoLock = niri-pip.cargoLock."Cargo.lock";

  meta = {
    description = "Picture-in-Picture and sticky-window controller for the niri compositor";
    homepage = "https://github.com/t1ktakdev/niri-pip";
    license = lib.licenses.mit;
    platforms = lib.platforms.linux;
    mainProgram = "niripip";
  };
}
