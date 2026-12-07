{ den, ... }: {
  den.aspects.profiles.users.base = {
    includes = [
      (den.batteries.user-shell "zsh")
      den.aspects.defaults.nixosUserGroups
      den.aspects.cli.nh
      den.aspects.cli.nixIndex
    ];

    homeManager = { config, ... }: {
      programs.home-manager.enable = true;

      xdg = {
        enable = true;
        userDirs = {
          enable = true;
          setSessionVariables = true;
          createDirectories = true;
          projects = "${config.home.homeDirectory}/Projects";
          templates = null;
          publicShare = null;
        };
      };

      programs.less.enable = true;
    };
  };
}
