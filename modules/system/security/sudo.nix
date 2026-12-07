{
  den.aspects.security.sudo = {
    nixos.security = {
      sudo.enable = false;
      sudo-rs = {
        enable = true;
        wheelNeedsPassword = true;
        extraConfig = ''
          Defaults timestamp_timeout=5
        '';
      };
    };

    # nix-darwin has no sudo-rs
    darwin.security.sudo.extraConfig = ''
      Defaults timestamp_timeout=5
      %admin ALL=(ALL) PASSWD: ALL
    '';
  };
}
