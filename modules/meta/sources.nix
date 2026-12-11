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
# or let `just sources` / `just upp` do it).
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
{ config, lib, ... }: {
  options.nvfetcher = lib.mkOption {
    # One free-form table per package, so any nvfetcher/nvchecker key is allowed.
    type = lib.types.attrsOf (lib.types.attrsOf lib.types.anything);
    default = { };
    description = "nvfetcher entries, keyed by package name; rendered to nvfetcher.toml.";
  };

  config = {
    _module.args.sources = pkgs: pkgs.callPackage ../../_sources/generated.nix { };

    perSystem.files.file."nvfetcher.toml".toml = config.nvfetcher;
  };
}
