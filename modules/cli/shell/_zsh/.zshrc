# vim:ft=zsh
# shellcheck shell=bash
# shellcheck disable=SC1036,SC2034,SC2296,SC2154

# __________       .__
# \____    /  _____|  |_________   ____
#   /     /  /  ___/  |  \_  __ \_/ ___\
#  /     /_  \___ \|   Y  \  | \/\  \___
# /_______ \/____  >___|  /__|    \___  >
#         \/     \/     \/            \/
#
# Z-Shell Configuration File

# Enable Powerlevel10k instant prompt. Should stay close to the top of ~/.zshrc.
p10k_prompt="${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh"
[[ -r "$p10k_prompt" ]] && source "$p10k_prompt"

# Autoloads
autoload -U colors && colors
autoload zmv

shell_config="${XDG_CONFIG_HOME:="$HOME/.config"}/shell"

# env variables
# shellcheck source=/dev/null
for file in "${shell_config}"/**/*.env(N); do source "$file"; done

# Source shell aliases
# shellcheck source=/dev/null
for file in "${shell_config}"/alias*(N); do source "$file"; done

# Source shell functions
[[ -d "${shell_config}/functions" ]] && fpath=("${shell_config}/functions" $fpath) && autoload -Uz "${shell_config}/functions"/*(.:t)

# Source Z-Shell configuration files
# shellcheck source=/dev/null
for file in "${ZDOTDIR:="$HOME/.config/zsh"}"/extras/**/*.zsh(N); do source "$file"; done

# Automatically remove duplicates from these arrays
typeset -U path cdpath fpath manpath

# Load zsh/zpty module
zmodload zsh/zpty

# Plugins - managed with Zinit
load=light

# Load prompt first - without investigating and no turbo mode.
zinit ice depth=1
zinit ${load}-mode for \
  romkatv/powerlevel10k \
  mroth/evalcache \
  jeffreytse/zsh-vi-mode

zinit wait lucid ${load}-mode for \
  atinit"zicompinit; zicdreplay" \
  zdharma-continuum/fast-syntax-highlighting \
  Aloxaf/fzf-tab \
  atload"_zsh_autosuggest_start" \
  zsh-users/zsh-autosuggestions \
  blockf atpull"zinit creinstall -q ." \
  zsh-users/zsh-completions \
  nix-community/nix-zsh-completions

zinit wait lucid ${load}-mode for \
  MichaelAquilina/zsh-you-should-use \
  hlissner/zsh-autopair \
  mollifier/cd-gitroot \
  Tarrasch/zsh-bd \
  OMZP::sudo

zinit ice wait"1" lucid
zinit ${load} mellbourn/zabb

[[ "$OSTYPE" == "darwin"* ]] && zinit ice depth=1 && zinit light zshzoo/macos

export \
  GPG_TTY=$TTY \
  LS_COLORS="$(vivid generate gruvbox-dark-soft)" \
  EZA_COLORS=$LS_COLORS \
  FILE_MANAGER=yazi
zstyle ':completion:*' list-colors ${(s.:.)LS_COLORS}

# Set other application defaults
[[ -f /etc/arch-release && ( -n $DISPLAY || -n $WAYLAND_DISPLAY ) ]] && export \
  BROWSER=zen-browser \
  READER=zathura \
  WM=dwl

# not cached: the hook embeds the nix store path of direnv
_evalcache "$(direnv hook zsh)"
command -v mise >/dev/null && _evalcache mise activate zsh
_evalcache zoxide init zsh
_evalcache fzf --zsh
_evalcache atuin init zsh --disable-up-arrow

_bind_atuin_search() {
  bindkey '^R' atuin-search
  bindkey -M emacs '^R' atuin-search
  bindkey -M viins '^R' atuin-search
  bindkey -M vicmd '^R' atuin-search
}
_bind_atuin_search
if (( $+functions[zvm_after_init] )); then
  functions[zvm_after_init]+=$'\n_bind_atuin_search'
else
  zvm_after_init() { _bind_atuin_search }
fi

[[ -n "$TMUX" ]] && export TERM=tmux-256color
