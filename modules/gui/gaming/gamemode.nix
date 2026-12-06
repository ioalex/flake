{
  den.aspects.gaming.gamemode = {
    nixos.programs.gamemode = {
      enable = true;
      settings.general.renice = 10;
    };

    provides.to-users.user.extraGroups = [ "gamemode" ];
  };
}
