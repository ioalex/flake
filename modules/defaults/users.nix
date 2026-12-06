{ lib, ... }:
{
  den.aspects.defaults.nixosUserGroups.includes = [
    (
      { host, user, ... }:
      lib.optionalAttrs (host.class == "nixos") {
        user.extraGroups = [
          "video"
          "input"
        ];
      }
    )
  ];

  den.aspects.defaults.trustedUsers.includes = [
    (
      { host, ... }:
      lib.optionalAttrs (host.class == "nixos") {
        nixos.nix.settings.trusted-users = map (u: u.userName) (lib.attrValues host.users);
      }
    )
  ];
}
