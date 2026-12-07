{ lib, ... }: {
  den.aspects.boot.splash = {
    # boot.quiet is left out while debugging the slow initrd: the "details" theme
    # then shows every kernel and systemd status line. To get the pretty splash
    # back, restore `includes = [ den.aspects.boot.quiet ];` (add `den` to the
    # args), drop the theme line, and re-enable stylix.targets.plymouth.
    nixos.boot.plymouth = {
      enable = true;
      theme = lib.mkForce "details";
    };
  };
}
