{ den, ... }: {
  den.aspects.profiles.hosts.server = {
    includes = [ den.aspects.virtualisation.docker ];

    # Linger every user on the host, user services start at boot without user login
    provides.to-users.user.linger = true;
  };
}
