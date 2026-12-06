{
  den.aspects.dev.git.homeManager =
    { lib, pkgs, ... }:
    {
      programs.git = {
        enable = true;
        lfs.enable = true;

        # NixOS hosts get git from profiles.hosts.base (root and recovery need it too),
        # so skip the second copy there. Darwin has no system git, so HM installs it.
        package = lib.mkIf pkgs.stdenv.hostPlatform.isLinux null;
      };
    };
}
