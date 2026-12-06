{
  den.aspects.dev.mise.homeManager = {
    programs.mise = {
      enable = true;
      globalConfig = {
        settings = {
          not_found_auto_install = false;
          disable_tools = [ "python" ];
          verbose = false;
        };
        tools = {
          nodejs = "latest";
          "github:pnpm/pnpm" = "latest";
          python = "latest";
          uv = "latest";
          lua = "5.1";
          go = "latest";
          gup = "latest";
          rust = "latest";
          ghq = "latest";
        };
      };
    };
  };
}
