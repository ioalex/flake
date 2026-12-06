{
  den.aspects.cli.tealdeer.homeManager = {
    programs.tealdeer = {
      enable = true;
      enableAutoUpdates = true;
      settings = {
        display = {
          compact = false;
          use_pager = false;
        };
        style = {
          command_name = {
            foreground = "green";
          };
          example_text = {
            foreground = "yellow";
          };
          example_code = {
            foreground = "blue";
          };
          example_variable = {
            foreground = "blue";
            underline = true;
          };
        };
        updates = {
          auto_update = true;
          auto_update_interval_hours = 168;
        };
      };
    };
  };
}
