{
  den.aspects.dev.gh.homeManager = {
    programs.gh = {
      enable = true;
      gitCredentialHelper.enable = false;
      # hosts = {
      #   "github.com" = {
      #     user = "ioalex";
      #   };
      # };
      settings = {
        git_protocol = "ssh";
        prompt = "enabled";
        pager = "bat";
        color_labels = "enabled";
        spinner = "enabled";
        aliases = {
          co = "pr checkout";
          pv = "pr view";
        };
      };
    };
  };
}
