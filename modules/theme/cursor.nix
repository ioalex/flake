{
  den.aspects.theme.stylix.nixos =
    { pkgs, ... }:
    {
      stylix.cursor = {
        package = pkgs.bibata-cursors;
        name = "Bibata-Modern-Classic";
        size = 24;
      };

      environment.systemPackages = [ pkgs.bibata-cursors ];

      home-manager.sharedModules = [ { stylix.targets.x11.enable = true; } ];
    };
}
