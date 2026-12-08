{ den, ... }:
let
  inherit (den.aspects) cli;
in
{
  den.aspects.profiles.users.cli = {
    includes = with cli; [
      # shells (cli/shell)
      zsh
      bash

      # multiplexer
      tmux

      # ssh client
      ssh

      # personal scripts
      scripts

      # everyday tools
      archive
      atuin
      bashmount
      bat
      curl
      eza
      fastfetch
      fd
      fzf
      gpg
      htop
      man
      tealdeer
      vivid
      wget
      yazi
      mnamer
      zoxide
      glow

      ripgrep
      pass
      yt-dlp
      wavemon

      rtorrent
      cava
      rmpc
    ];

    homeManager = { lib, pkgs, ... }: {
      home.packages =
        (with pkgs; [
          manix
          duf
          dust
          coreutils
          findutils
          moreutils
          dateutils
          gnused
          sd
          rename
          gnugrep
          procs
          pv
          entr
          nvd
          jq
          bind
          ddgr
          lnav
          cbonsai
          weathr
        ])
        ++ lib.optionals pkgs.stdenv.hostPlatform.isLinux (
          with pkgs;
          [
            sysz
            safe-rm
            smem
            usbutils
          ]
        );
    };
  };
}
