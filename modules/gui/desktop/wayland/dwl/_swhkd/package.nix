{
  lib,
  rustPlatform,
  fetchFromGitHub,
  pkg-config,
  scdoc,
  udev,
}:

rustPlatform.buildRustPackage {
  pname = "swhkd";
  version = "1.3.0-unstable-2026-04-26";

  src = fetchFromGitHub {
    owner = "waycrate";
    repo = "swhkd";
    rev = "cbbfc4a981aa263155e3216a42549c9a3ae645fe";
    hash = "sha256-Q1EaYUfSMKkwKq+GfBDPIjfe4oS0rhwpPD1sS9nvKpI=";
  };

  # Git dep `sweet` is not on crates.io. Keep Cargo.lock next to this
  # file; the hash matches waycrate/sweet@797d88b (the lock's rev).
  cargoLock = {
    lockFile = ./Cargo.lock;
    outputHashes = {
      "sweet-0.4.0" = "sha256-Ky2afQ5HyO1a6YT8Jjl6az1jczq+MBKeuRmFwmcvg6U=";
    };
  };

  nativeBuildInputs = [
    pkg-config
    scdoc
  ];

  buildInputs = [ udev ];

  # Tests need evdev/uinput privileges.
  doCheck = false;

  # no_rfkill avoids swhkd touching rfkill and killing Wi-Fi
  # (waycrate/swhkd#254). The feature lives on the swhkd crate only.
  buildPhase = ''
    runHook preBuild
    cargo build --release --offline --bin swhkd --features no_rfkill
    cargo build --release --offline --bin swhks
    runHook postBuild
  '';

  postBuild = ''
    for f in docs/*.scd; do
      if [ -f "$f" ]; then
        target="''${f%.scd}"
        scdoc < "$f" | gzip > "$target.gz"
      fi
    done
  '';

  installPhase = ''
    runHook preInstall
    install -Dm755 target/release/swhkd $out/bin/swhkd
    install -Dm755 target/release/swhks $out/bin/swhks
    find ./docs -type f -name "*.1.gz" -exec install -Dm644 {} -t $out/share/man/man1 \;
    find ./docs -type f -name "*.5.gz" -exec install -Dm644 {} -t $out/share/man/man5 \;
    runHook postInstall
  '';

  meta = {
    description = "Simple Wayland HotKey Daemon";
    homepage = "https://github.com/waycrate/swhkd";
    license = lib.licenses.bsd2;
    platforms = lib.platforms.linux;
    mainProgram = "swhkd";
  };
}
