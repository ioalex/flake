{ den, lib, ... }:
let
  inherit (den.aspects) gui services;
in
{
  den.aspects.profiles.users.desktop = {
    includes = [
      (
        { host, ... }:
        {
          includes =
            lib.optionals (host.class == "nixos") [
              gui.niri
              gui.noctalia
              gui.luciole
              gui.waylandCommon
              gui.foot
              gui.fuzzel
              services.playerctld
              gui.mpv
              gui.imv
              gui.mimeApps
            ]
            ++ lib.optionals (host.class == "darwin") [
              gui.aerospace
              gui.jankyborders
              gui.hammerspoon
              gui.ghostty
              gui.linearmouse
              gui.iina
            ];
        }
      )
    ];
  };
}
