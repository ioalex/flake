autoload -Uz add-zsh-hook

# set terminal title
function _set_title_precmd() {
  print -Pn "\e]2;%~\a"
}
function _set_title_preexec() {
  print -n "\e]2;${1:gs/%/%%} : $(print -Pn '%~')\a"
}
add-zsh-hook precmd _set_title_precmd
add-zsh-hook preexec _set_title_preexec

# re-highlight hook for fzf-tab
function _fzf_tab_rehighlight() { (( $+functions[_zsh_highlight] )) && _zsh_highlight; zle reset-prompt }
zle -N _fzf_tab_rehighlight
autoload -Uz add-zle-hook-widget
add-zle-hook-widget line-pre-redraw _fzf_tab_rehighlight
