# vim:ft=zsh
# shellcheck shell=bash

export ZVM_SYSTEM_CLIPBOARD_ENABLED=true
[[ $OSTYPE == darwin* ]] && export ZVM_OPEN_CMD=open || export ZVM_OPEN_CMD=xdg-open

function zvm_after_init() {
  bindkey '^[[1;5C' forward-word
  bindkey '^[[1;5D' backward-word
  bindkey -M vicmd 'H' beginning-of-line
  bindkey -M vicmd 'L' end-of-line
  bindkey -M viins '^e' edit-command-line
  bindkey -M vicmd '^e' edit-command-line
  bindkey -M viins '^L' clear-screen
  bindkey '^F' _fzf_file_no_hidden
}

autoload edit-command-line; zle -N edit-command-line
