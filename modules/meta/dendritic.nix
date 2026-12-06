{
  lib,
  inputs,
  ...
}:
{
  flake-file.inputs = {
    import-tree.url = "github:denful/import-tree";
    flake-file.url = "github:denful/flake-file";
    den.url = "github:denful/den";
  };

  imports = [
    (inputs.den.flakeModules.dendritic or { })
    (inputs.flake-file.flakeModules.dendritic or { })
    (inputs.flake-file.flakeModules.auto-follow or { })
  ];
}
