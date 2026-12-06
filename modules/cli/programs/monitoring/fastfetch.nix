{
  den.aspects.cli.fastfetch.homeManager = {
    programs.fastfetch = {
      enable = true;
      settings = {
        logo = {
          type = "small";
        };
        display = {
          separator = " ";
        };
        modules = [
          {
            type = "title";
            keyWidth = 10;
          }
          {
            type = "custom";
            format = "";
          }
          {
            type = "os";
            key = "~ ";
            keyColor = "34";
          }
          {
            type = "kernel";
            key = "~ ";
            keyColor = "34";
          }
          {
            type = "packages";
            format = "{} pkgs";
            key = "~ ";
            keyColor = "34";
          }
          {
            type = "shell";
            key = "~ ";
            keyColor = "34";
          }
          {
            type = "terminal";
            key = "~ ";
            keyColor = "34";
          }
          {
            type = "wm";
            key = "~ ";
            keyColor = "34";
          }
          "break"
        ];
      };
    };
  };
}
