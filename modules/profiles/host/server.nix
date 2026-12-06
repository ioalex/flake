{ den, lib, ... }:
{
  den.aspects.profiles.hosts.server.includes = [
    den.aspects.virtualisation.docker

    # Linger every user on the host, user services start at boot without user login
    (
      { host, ... }:
      lib.optionalAttrs (host.class == "nixos") {
        nixos.users.users = lib.mapAttrs' (
          _: u: lib.nameValuePair u.userName { linger = true; }
        ) host.users;
      }
    )
  ];
}
