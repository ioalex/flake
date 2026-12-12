{ lib, ... }: {
  den.aspects.security.sopsPasswords.nixos =
    { config, host, ... }:
    let
      names = [ "root" ] ++ host.userNames;
    in
    {
      # decrypted to /run/secrets-for-users before users are created
      sops.secrets = lib.genAttrs (map (n: "${n}-password") names) (_: {
        neededForUsers = true;
      });

      users.users = lib.genAttrs names (n: {
        hashedPasswordFile = config.sops.secrets."${n}-password".path;
      });
    };
}
