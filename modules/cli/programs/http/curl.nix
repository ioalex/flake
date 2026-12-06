{
  den.aspects.cli.curl.homeManager = { pkgs, ... }: {
    home.packages = with pkgs; [
      curl
      curlie
    ];

    xdg.configFile."curlrc".text = ''
      user-agent = "Mozilla/5.0 (X11; Linux x86_64; rv:60.0) Gecko/20100101 Firefox/60.0"
      connect-timeout = 10
      ipv4
      progress-bar
      referer = ";auto"
      remote-time
      show-error
      verbose
    '';
  };
}
