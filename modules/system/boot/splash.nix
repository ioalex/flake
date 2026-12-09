{ den, lib, ... }: {
  den.aspects.boot.splash = {
    includes = [ den.aspects.boot.quiet ];
    # text "details" theme; stylix's plymouth target only ships its own logo theme
    nixos.boot.plymouth = {
      enable = true;
      theme = lib.mkForce "details";
    };
  };
}
