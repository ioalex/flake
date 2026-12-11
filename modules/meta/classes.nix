# Custom den classes. Each is a den.classes entry plus a route policy,
# the same mechanism den uses for its own `os`, `user` and `wsl` classes.
{ den, lib, ... }:
let
  onPlatform = suffix: host: lib.hasSuffix suffix (host.system or "");
in
{
  den = {
    classes = {
      persist.description = "State kept across boots, forwarded to preservation.preserveAt./persist";
      homeLinux.description = "Home Manager config for Linux hosts only";
      homeDarwin.description = "Home Manager config for darwin hosts only";
      brew.description = "Homebrew casks, brews, taps and masApps, forwarded to darwin homebrew";
    };

    default.includes = [
      den.policies.persist-to-host
      den.policies.home-platforms
      den.policies.brew-to-darwin
    ];

    # persist.directories = [ "/var/lib/foo" ]; persist.files = [ ... ];
    # Only on nixos hosts with storage.impermanence enabled, and only where the
    # preservation module is imported.
    policies = {
      persist-to-host =
        { host, ... }:
        lib.optional
          (
            (host.class or null) == "nixos"
            && lib.attrByPath [ "settings" "storage" "impermanence" "enable" ] false host
          )
          (
            den.lib.policy.route {
              fromClass = "persist";
              intoClass = "nixos";
              path = [
                "preservation"
                "preserveAt"
                "/persist"
              ];
              guard = { options, ... }: options ? preservation;
              receiver = host;
            }
          );

      # homeLinux / homeDarwin merge into homeManager when the host platform matches,
      # replacing `lib.mkIf pkgs.stdenv.hostPlatform.isLinux` wrappers.
      home-platforms =
        { host, ... }:
        lib.optional (onPlatform "-linux" host) (
          den.lib.policy.route {
            fromClass = "homeLinux";
            intoClass = "homeManager";
            path = [ ];
          }
        )
        ++ lib.optional (onPlatform "-darwin" host) (
          den.lib.policy.route {
            fromClass = "homeDarwin";
            intoClass = "homeManager";
            path = [ ];
          }
        );

      # brew.casks = [ "slack" ]; also brew.brews, brew.taps, brew.masApps.
      # Works from host and user aspects; ignored on hosts that are not darwin.
      brew-to-darwin =
        { host, ... }:
        lib.optional ((host.class or null) == "darwin") (
          den.lib.policy.route {
            fromClass = "brew";
            intoClass = "darwin";
            path = [ "homebrew" ];
            receiver = host;
          }
        );
    };
  };
}
