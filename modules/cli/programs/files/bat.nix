{
  den.aspects.cli.bat.homeManager = { pkgs, ... }: {
    programs.bat = {
      enable = true;
      extraPackages = with pkgs.bat-extras; [
        batman
        batpipe
        batgrep
        batdiff
        batwatch
      ];
    };

    xdg.configFile."bat/bat.conf".text = ''
      --theme=gruvbox-dark
      --italic-text=always
      --paging=auto
      --style=numbers,changes,grid
    '';
  };
}
