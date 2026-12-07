# vim:ft=zsh
# shellcheck shell=bash

# command-not-found hook from nix-index
[[ -r "${XDG_DATA_HOME:-$HOME/.local/share}/nix-index/command-not-found.sh" ]] \
  && source "${XDG_DATA_HOME:-$HOME/.local/share}/nix-index/command-not-found.sh"
