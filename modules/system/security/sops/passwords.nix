{ lib, ... }: {
  den.aspects.security.sopsPasswords.includes = [
    (
      { host, ... }:
      lib.optionalAttrs (host.class == "nixos") {
        nixos =
          { config, ... }:
          let
            names = [ "root" ] ++ map (u: u.userName) (lib.attrValues host.users);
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
    )
  ];
}
