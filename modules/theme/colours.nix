{
  den.aspects.theme.colours =
    let
      common =
        { pkgs, ... }:
        {
          stylix = {
            polarity = "dark";
            base16Scheme = "${pkgs.base16-schemes}/share/themes/gruvbox-dark-hard.yaml";
          };
        };
    in
    {
      nixos = common;
      darwin = common;
    };
}
