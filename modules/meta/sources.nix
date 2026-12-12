# nvfetcher-managed sources (see _sources/ at the repo root).
#
# Each aspect declares its own nvfetcher entry next to its package:
#
#   nvfetcher.niri-pip = {
#     src.github = "t1ktakdev/niri-pip"; # latest GitHub release
#     fetch.github = "t1ktakdev/niri-pip";
#     cargo_lock = [ "Cargo.lock" ]; # Rust only
#   };
#
# sini/files renders all entries into nvfetcher.toml (run `nix run .#write-files`,
# or let `just sources` / `just upp` do it). The output uses
# one flat table per package with dotted keys (src.github = ...), not nested
# [pkg.src] subtables.
#
# Every module can also take `sources` as a module argument: a function from a
# package set to the attrset in _sources/generated.nix, e.g.
#
#   { sources, ... }:
#   ...
#   let
#     niri-pip = pkgs.callPackage ./_niri-pip/package.nix {
#       inherit (sources pkgs) niri-pip;
#     };
#   in
#
# It takes pkgs because the fetchers differ per host platform, and a flake-level
# module argument can't know which platform is being evaluated.
{ config, lib, ... }:
let
  comments.cargo_lock = "# Compute outputHashes for git dependencies in Cargo.lock";
  key = k: if builtins.match "[A-Za-z0-9_-]+" k != null then k else builtins.toJSON k;
  lines =
    prefix: attrs:
    lib.concatMap (
      k:
      let
        p = prefix ++ [ (key k) ];
        v = attrs.${k};
      in
      if builtins.isAttrs v then
        lines p v
      else
        lib.optional (prefix == [ ] && comments ? ${k}) comments.${k}
        ++ [ "${lib.concatStringsSep "." p} = ${builtins.toJSON v}" ]
    ) (sortKeys attrs);
  # nvfetcher's usual reading order; anything else goes after, alphabetically.
  order = [
    "src"
    "fetch"
    "git"
    "cargo_lock"
    "extract"
    "passthru"
  ];
  rank =
    k:
    let
      i = lib.lists.findFirstIndex (x: x == k) null order;
    in
    if i == null then 99 else i;
  render =
    entries:
    lib.concatStringsSep "\n\n" (
      lib.mapAttrsToList (name: e: lib.concatStringsSep "\n" ([ "[${key name}]" ] ++ lines [ ] e)) entries
    )
    + "\n";
  sortKeys =
    a: lib.sort (x: y: if rank x == rank y then x < y else rank x < rank y) (builtins.attrNames a);
in
{
  options.nvfetcher = lib.mkOption {
    # One free-form table per package, so any nvfetcher/nvchecker key is allowed.
    type = lib.types.attrsOf (lib.types.attrsOf lib.types.anything);
    default = { };
    description = "nvfetcher entries, keyed by package name; rendered to nvfetcher.toml.";
  };

  config = {
    _module.args.sources = pkgs: pkgs.callPackage ../../_sources/generated.nix { };

    perSystem.files.file."nvfetcher.toml".text = render config.nvfetcher;
  };
}
