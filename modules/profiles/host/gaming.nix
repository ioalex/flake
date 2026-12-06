{ den, ... }:
let
  inherit (den.aspects) gaming;
in
{
  den.aspects.profiles.hosts.gaming.includes = [
    gaming.steam
    gaming.proton
    gaming.gamescope
    gaming.gamemode
    gaming.mangohud
    gaming.runelite
  ];
}
