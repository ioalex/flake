{ den, ... }:
let
  appleColorEmojiForLinux =
    pkgs:
    pkgs.stdenvNoCC.mkDerivation rec {
      pname = "apple-color-emoji";
      version = "macos-26-20260722-484daf4e";
      src = pkgs.fetchurl {
        url = "https://github.com/samuelngs/apple-emoji-ttf/releases/download/${version}/AppleColorEmoji-Linux.ttf";
        hash = "sha256-43x69iZaxKCvbVe8ZehhCad22ZZug0MzRVf2PaSCUW8=";
      };
      dontUnpack = true;
      installPhase = ''
        runHook preInstall
        install -Dm644 "$src" "$out/share/fonts/truetype/AppleColorEmoji.ttf"
        runHook postInstall
      '';
      meta = with pkgs.lib; {
        description = "Apple Color Emoji, converted for Linux";
        homepage = "https://github.com/samuelngs/apple-emoji-ttf";
        license = licenses.unfree;
        platforms = platforms.linux;
        sourceProvenance = [ sourceTypes.binaryNativeCode ];
      };
    };
  systemEmojiPlaceholder =
    pkgs:
    pkgs.runCommand "apple-color-emoji-system" { } ''
      mkdir -p "$out"
    '';
in
{
  den.aspects.theme.fonts = {
    includes = [ (den.batteries.unfree [ "apple-color-emoji" ]) ];

    nixos =
      { pkgs, ... }:
      {
        stylix = {
          fonts.sansSerif = {
            package = pkgs.overpass;
            name = "Overpass";
          };
          fonts.serif = {
            package = pkgs.eb-garamond;
            name = "EB Garamond";
          };
          fonts.monospace = {
            package = pkgs.nerd-fonts.jetbrains-mono;
            name = "JetBrainsMono Nerd Font";
          };
          fonts.emoji = {
            package = appleColorEmojiForLinux pkgs;
            name = "Apple Color Emoji";
          };
          targets.font-packages.enable = true;
          targets.fontconfig.enable = true;
        };
        fonts.packages = [ pkgs.nerd-fonts.symbols-only ];
        fonts.fontconfig = {
          antialias = true;
          hinting = {
            enable = true;
            style = "slight";
          };
          subpixel.rgba = "none";
          # fallbacks Stylix defaultFonts don't cover
          localConf = ''
            <fontconfig>
              <alias>
                <family>Overpass</family>
                <prefer>
                  <family>Overpass</family>
                  <family>Symbols Nerd Font</family>
                  <family>Apple Color Emoji</family>
                </prefer>
              </alias>
              <alias>
                <family>EB Garamond</family>
                <prefer>
                  <family>EB Garamond</family>
                  <family>Symbols Nerd Font</family>
                  <family>Apple Color Emoji</family>
                </prefer>
              </alias>
              <alias binding="strong">
                <family>Noto Color Emoji</family>
                <prefer>
                  <family>Apple Color Emoji</family>
                </prefer>
              </alias>
            </fontconfig>
          '';
        };
      };

    darwin =
      { pkgs, ... }:
      {
        stylix = {
          fonts.sansSerif = {
            package = pkgs.overpass;
            name = "Overpass";
          };
          fonts.serif = {
            package = pkgs.eb-garamond;
            name = "EB Garamond";
          };
          fonts.monospace = {
            package = pkgs.nerd-fonts.jetbrains-mono;
            name = "JetBrainsMono Nerd Font";
          };
          fonts.emoji = {
            package = systemEmojiPlaceholder pkgs;
            name = "Apple Color Emoji";
          };
          targets.font-packages.enable = true;
        };
        fonts.packages = [ pkgs.nerd-fonts.symbols-only ];
      };
  };
}
