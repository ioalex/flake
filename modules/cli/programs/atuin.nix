{
  den.aspects.cli.atuin.homeManager = { config, ... }: {
    programs.atuin = {
      enable = true;
      enableZshIntegration = false;
      forceOverwriteSettings = true;
      settings = {
        dialect = "uk";
        sync_frequency = "5m";
        invert = true;
        inline_height = 25;
        enter_accept = true;
        logs = {
          dir = "${config.home.homeDirectory}/.local/state/atuin";
        };
        theme = {
          name = "gruvbox-dark";
        };
      };
      themes = {
        "gruvbox-dark" = {
          theme.name = "gruvbox-dark";
          colors = {
            Base = "#ebdbb2";
            Title = "#b8bb26";
            Important = "#fabd2f";
            Annotation = "#928374";
            Muted = "#928374";
            Guidance = "#83a598";
            AlertInfo = "#8ec07c";
            AlertWarn = "#fe8019";
            AlertError = "#fb4934";
          };
        };
      };
    };
  };
}
