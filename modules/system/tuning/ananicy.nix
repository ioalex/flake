{
  den.aspects.tuning.ananicy.nixos =
    { pkgs, ... }:
    {
      services.ananicy = {
        enable = true;
        package = pkgs.ananicy-cpp;
        rulesProvider = pkgs.runCommand "ananicy-rules-cachyos-no-games" { } ''
          mkdir -p $out
          cp -a ${pkgs.ananicy-rules-cachyos}/. $out/
          chmod -R u+w $out
          rm -rf "$out/etc/ananicy.d/00-default/Games"
        '';
      };
    };
}
