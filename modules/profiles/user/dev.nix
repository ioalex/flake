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

      # languages and toolchains
      mise
      python
      npm
      gup
      stylua
      prettier

      # tools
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
