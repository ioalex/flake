{
  den.aspects.dev.git = {
    homeManager.programs.git = {
      enable = true;
      lfs.enable = true;
    };

    # NixOS hosts get git from profiles.hosts.base (root and recovery need it too),
    # so skip the second copy there. Darwin has no system git, so HM installs it.
    homeLinux.programs.git.package = null;
  };
}
