{
  den.aspects.dev.delta.homeManager = { lib, ... }: {
    programs = {
      delta = {
        enable = true;
        enableGitIntegration = true;
        options = {
          features = "decorations";
          plus-style = "syntax #012800";
          minus-style = "syntax #340001";
          syntax-theme = "gruvbox-dark";
          navigate = true;
          light = false;
          interactive.keep-plus-minus-markers = false;
          decorations = {
            commit-decoration-style = "blue ol";
            commit-style = "raw";
            file-style = "omit";
            hunk-header-decoration-style = "blue box";
            hunk-header-file-style = "red";
            hunk-header-line-number-style = "#067a00";
            hunk-header-style = "file line-number syntax";
          };
        };
      };
      git = {
        settings = {
          core.pager = "delta";
          pager.reflog = "delta";
        };
        iniContent.interactive.diffFilter = lib.mkForce "delta --color-only --features=interactive";
      };
    };
  };
}
