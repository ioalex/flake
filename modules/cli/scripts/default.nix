{
  den.aspects.cli.scripts.homeManager = { config, ... }: {
    # _bin is not populated yet (git does not track empty directories), so skip the
    # existence check until it holds files
    home.file.".local/scripts" = config.dots.link {
      path = "modules/cli/scripts/_bin";
      check = false;
    };
  };
}
