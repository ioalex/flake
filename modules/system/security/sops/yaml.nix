{ config, lib, ... }:
let
  allHosts = lib.concatMapAttrs (_system: hosts: hosts) config.den.hosts;
  hostNames = lib.attrNames hosts;
  # Every host-user entry with an age key, as { name, key }.
  hostUserEntries = lib.concatMap (
    host:
    lib.mapAttrsToList (name: user: {
      inherit name;
      inherit (user) ageKey;
    }) (lib.filterAttrs (_: user: user.ageKey != null) host.users)
  ) (lib.attrValues allHosts);
  # Recipients of a host's own secrets: its users that have a key.
  hostUsers = host: lib.filter (name: userKeys ? ${name}) (lib.attrNames allHosts.${host}.users);
  # Hosts and users that declare an `ageKey`.
  hosts = lib.filterAttrs (_: host: host.ageKey != null) allHosts;
  recipients = userKeys // lib.mapAttrs (_: host: host.ageKey) hosts;
  # The den.users registry, so a user on no host still gets a personal rule.
  registryEntries =
    lib.mapAttrsToList
      (name: user: {
        inherit name;
        inherit (user) ageKey;
      })
      (
        lib.filterAttrs (_: user: builtins.isAttrs user && (user.ageKey or null) != null) config.den.users
      );
  # Host rules are encrypted to the host's users and that host.
  rule = comment: path: names: [
    "  # ${comment}"
    "  - path_regex: ${path}"
    "    key_groups:"
    "      - age: [${lib.concatMapStringsSep ", " (name: "*${name}") names}]"
  ];
  rules =
    lib.concatMap (
      user: rule "personal secrets - read by Home Manager on any host" "secrets/${user}\\.yaml$" [ user ]
    ) userNames
    ++ lib.concatMap (
      host: rule "${host} system secrets" "secrets/${host}\\.yaml$" (hostUsers host ++ [ host ])
    ) hostNames
    ++ lib.concatMap (
      host:
      rule "${host} syncthing device identity (cert/key)" "secrets/syncthing/${host}\\.yaml$" (
        hostUsers host ++ [ host ]
      )
    ) hostNames;
  # Anchors are kept because `just install-atlas` reads `&atlas` from this file.
  sopsYaml = lib.concatLines (
    [ "keys:" ]
    ++ lib.mapAttrsToList (name: key: "  - &${name} ${key}") recipients
    ++ [ "creation_rules:" ]
    ++ rules
  );
  userEntries = hostUserEntries ++ registryEntries;
  # One key per user name; conflicting keys across hosts are an error.
  userKeys = lib.foldl' (
    acc: e:
    if acc ? ${e.name} && acc.${e.name} != e.ageKey then
      throw "files: user ${e.name} has conflicting age keys: ${acc.${e.name}} and ${e.ageKey}"
    else
      acc // { ${e.name} = e.ageKey; }
  ) { } userEntries;
  userNames = lib.attrNames userKeys;
in
{
  perSystem.files.file.".sops.yaml".text = sopsYaml;
}
