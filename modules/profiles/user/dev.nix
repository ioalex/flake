{ den, ... }:
let
  inherit (den.aspects) dev;
in
{
  den.aspects.profiles.users.dev = {
    includes = with dev; [
      # editors
      nvim
      emacs
      zed
      vscodium

      # vcs
      git
      delta
      gh
      gh-dash
      gitui
      gfold
      commitizen
      ghq

      # languages and toolchains
      node
      python
      go
      rust
      lua
      stylua
      prettier

      # tools
      direnv
      tokei
      ovw
      zeal

      # containers
      ducker

      # ai
      claudeCode
      codex
      claude
      chatgpt
      antigravityCli
      grok
      grokBot

    ];

    homeManager = { pkgs, ... }: {
      home.packages = with pkgs; [
        difftastic
        prek
        forgejo-cli
        hut
        tree-sitter
        treefmt
        checkbashisms
        shellcheck
        pandoc
        tectonic-unwrapped
        tex-fmt
        taplo
        just
      ];
    };
  };
}
