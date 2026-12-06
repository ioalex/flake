{
  den.aspects.cli.fd.homeManager = {
    programs.fd = {
      enable = true;
      extraOptions = [
        "--no-ignore"
        "--absolute-path"
      ];
      hidden = true;
    };
  };
}
