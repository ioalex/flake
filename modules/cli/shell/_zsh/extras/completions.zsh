# vim:ft=zsh
# shellcheck shell=bash
# shellcheck disable=SC1009,SC1073,SC1036,SC1072

# Completion
setopt ALWAYS_TO_END                       # Move cursor to end if word had one match
setopt AUTO_LIST                           # Automatically list choices on ambiguous completion.
setopt AUTO_PARAM_SLASH                    # If a parameter is completed whose content is the name of a directory, then add a trailing slash instead of a space.
setopt AUTO_REMOVE_SLASH                   # If a completion ends with a slash and you type a word delimiter, a slash, or a character that ends a command, remove the slash.
setopt COMPLETE_ALIASES                    # Prevents aliases on the command line from being internally substituted before completion is attempted.
setopt COMPLETE_IN_WORD                    # Complete from both ends of a word.
setopt HASH_LIST_ALL                       # Whenever a command completion or spelling correction is attempted, make sure the entire command path is hashed first.
unsetopt MENU_COMPLETE                     # On an ambiguous completion, instead of listing possibilities or beeping, insert the first match immediately.

fpath=("${ZDOTDIR:-$HOME/.config/zsh}/extras/completions" $fpath)

if [[ "$OSTYPE" == "darwin"* ]] && type brew &>/dev/null; then
  # Enable Homebrew's completions <docs.brew.sh/Shell-Completion>
  fpath=($(brew --prefix)/share/zsh/site-functions $fpath)
fi

# Load complist module
# Provides menu list for select completion results
zmodload -i zsh/complist

# Include hidden files
_comp_options+=(globdots)

# disable zsh bundled function mtools command mcd which causes a conflict.
#compdef -d mcd

# Files to ignore during completion
fignore=(DS_Store $fignore)

# Verbose completion results
zstyle ':completion:*' verbose true

# Group results by category
zstyle ':completion:*' group-name ''

# Show message while waiting for completion
zstyle ':completion:*' show-completer false

# Pretty messages during pagination (for native completion menu)
zstyle ':completion:*' list-prompt '%SAt %p: Hit TAB for more, or the character to insert%s'
zstyle ':completion:*' select-prompt '%SScrolling active: current selection at %p%s'

# Nicer format for completion messages
zstyle ':completion:*:corrections' format '%U%F{green}%d (errors: %e)%f%u'
zstyle ':completion:*:warnings' format '%F{202}%BSorry, no matches for: %F{214}%d%b'

# Improve autocompletion style
zstyle ':completion:::::' completer _expand _complete _ignored _approximate # Enable approximate matches for completion

# Case-insensitive completion only if there are no case-sensitive matches
zstyle ':completion:*' matcher-list '' 'm:{a-zA-Z}={A-Za-z}'

# fzf-tab
zstyle ':completion:*:git-checkout:*' sort false
zstyle ':completion:*:descriptions' format '[%d]'
zstyle ':completion:*' menu no
zstyle ':fzf-tab:*' group-colors $'\033[33m' $'\033[34m'
zstyle ':fzf-tab:*' use-fzf-default-opts yes
zstyle ':fzf-tab:*' fzf-flags --preview-window=right:50%:wrap
zstyle ':fzf-tab:*' switch-group '<' '>'
# zstyle ':fzf-tab:*' fzf-command ftb-tmux-popup

zstyle ':fzf-tab:complete:(cd|ls)' fzf-preview \
  'eza -1 --color=always $realpath'
zstyle ':fzf-tab:complete:*:*' fzf-preview '
  if [[ -d $realpath ]]; then
    eza --tree --level=2 --color=always $realpath
  elif [[ -f $realpath ]]; then
    bat --color=always --style=numbers --line-range=:100 $realpath 2>/dev/null \
      || cat $realpath
  fi
'
zstyle ':fzf-tab:complete:(-parameter-|-brace-parameter-|export|unset|expand):*' \
  fzf-preview 'echo ${(P)word}'
zstyle ':fzf-tab:complete:(\\|*/|)man:*' fzf-preview \
  'man $word 2>/dev/null | col -bx | bat --language=man --color=always --style=plain'
zstyle ':fzf-tab:complete:systemctl-*:*' fzf-preview \
  'SYSTEMD_COLORS=1 systemctl status $word 2>/dev/null'
zstyle ':fzf-tab:complete:(kill|ps):argument-rest' fzf-preview \
  '[[ $group == "[process ID]" ]] && ps --pid=$word -o cmd --no-header -w -w'
zstyle ':fzf-tab:complete:-command-:*' fzf-preview 'whatis $word 2>/dev/null || echo $word'
