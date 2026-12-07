{ den, lib, ... }: {
  den.aspects.boot.splash = {
    includes = [ den.aspects.boot.quiet ];

    nixos = {
      boot.plymouth = {
        enable = true;
        # Stylix will override theme
        theme = lib.mkDefault "bgrt";
      };
    };
  };
}
