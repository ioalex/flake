{
  den.aspects.dev.mise.homeManager = {
    programs.mise = {
      enable = true;
      globalConfig.settings = {
        not_found_auto_install = false;
        disable_tools = [ "python" ];
        verbose = false;
      };
    };
  };
}
