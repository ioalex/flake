{
  inputs,
  config,
  lib,
  ...
}:
let
  inherit (config) vars;

  brewTaps = {
    "homebrew/homebrew-core" = inputs.homebrew-core;
    "homebrew/homebrew-cask" = inputs.homebrew-cask;
    "buo/homebrew-cask-upgrade" = inputs.buo-tap;
    "lyraphase/homebrew-pcloud" = inputs.lyraphase-tap;
    "xykong/homebrew-tap" = inputs.xykong-tap;
  };

  isOfficial =
    tap:
    builtins.elem tap [
      "homebrew/homebrew-core"
      "homebrew/homebrew-cask"
    ];

  toBrewTap =
    tap:
    let
      parts = lib.splitString "/" tap;
      owner = builtins.elemAt parts 0;
      repo = builtins.elemAt parts 1;
    in
    "${owner}/${lib.removePrefix "homebrew-" repo}";

  trustedTaps = builtins.filter (tap: !(isOfficial tap)) (builtins.attrNames brewTaps);
in
{
  flake-file.inputs = {
    homebrew.url = "github:zhaofengli/nix-homebrew";

    homebrew-core = {
      url = "github:homebrew/homebrew-core";
      flake = false;
    };

    homebrew-cask = {
      url = "github:homebrew/homebrew-cask";
      flake = false;
    };

    buo-tap = {
      url = "github:buo/homebrew-cask-upgrade";
      flake = false;
    };

    lyraphase-tap = {
      url = "github:lyraphase/homebrew-pcloud";
      flake = false;
    };

    xykong-tap = {
      url = "github:xykong/homebrew-tap";
      flake = false;
    };
  };

  den.aspects.macos.brew.darwin = {
    imports = [ inputs.homebrew.darwinModules.nix-homebrew ];

    nix-homebrew = {
      enable = true;
      user = vars.username;
      enableRosetta = false;
      autoMigrate = true;
      taps = brewTaps;
      trust.taps = map toBrewTap trustedTaps;
      mutableTaps = false;
    };

    homebrew = {
      enable = true;
      user = vars.username;
      onActivation = {
        autoUpdate = false;
        upgrade = true;
        cleanup = "zap";
        extraFlags = [ "--verbose" ];
      };
      taps = map (tap: {
        name = toBrewTap tap;
        trusted = !(isOfficial tap);
      }) (builtins.attrNames brewTaps);
      brews = import ./_packages/formulae.nix;
      casks = import ./_packages/casks.nix;
      masApps = import ./_packages/mas.nix;
    };
  };
}
