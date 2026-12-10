{ den, ... }: {
  den.aspects.documents.obsidian = {
    includes = [ (den.batteries.unfree [ "obsidian" ]) ];

    homeLinux = {
      programs.obsidian = {
        enable = true;
        cli.enable = true;

        defaultSettings.app = {
          alwaysUpdateLinks = true;
          spellcheck = true;
        };
      };
    };

    brew.casks = [ "obsidian" ];
  };
}
