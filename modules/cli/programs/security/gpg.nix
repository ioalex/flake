{
  den.aspects.cli.gpg = {
    homeManager =
      {
        config,
        lib,
        user,
        ...
      }:
      {
        programs.gpg = {
          enable = true;
          homedir = "${config.xdg.dataHome}/gnupg";
          settings = {
            no-greeting = true;
            no-escape-from-lines = true;
            default-key = lib.mkIf (user.signingKey != null) user.signingKey;
            keyserver = "hkps://keys.openpgp.org";
            auto-key-locate = "hkps://keys.openpgp.org";
            keyserver-options = "no-honor-keyserver-url";
            default-preference-list = "SHA512 SHA384 SHA256 SHA224 AES256 AES192 AES ZLIB BZIP2 ZIP Uncompressed";
            personal-digest-preferences = "SHA512 SHA384 SHA256 SHA224";
          };
        };

        services.gpg-agent = {
          enable = true;
          defaultCacheTtl = 3600;
          maxCacheTtl = 28800;
        };
      };

    homeLinux = { pkgs, ... }: { services.gpg-agent.pinentry.package = pkgs.pinentry-gnome3; };

    homeDarwin = { pkgs, ... }: { services.gpg-agent.pinentry.package = pkgs.pinentry_mac; };
  };
}
