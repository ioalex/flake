{
  den.aspects.security.sudo = {
    nixos.security.sudo = {
      enable = true;
      wheelNeedsPassword = true;
      extraConfig = ''
        Defaults timestamp_timeout=5
        Defaults lecture=never
      '';
    };

    darwin.security.sudo.extraConfig = ''
      Defaults timestamp_timeout=5
      %admin ALL=(ALL) PASSWD: ALL
    '';
  };
}
