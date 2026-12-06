# shellcheck disable=SC1073,SC1058,SC1072
# Directory Stack aliases
for index ({1..9}) alias "$index"="cd +${index}"; unset index

# remove broken symlinks
alias rm-broken="rm -- *(-@D)"

# Suffix Aliases
[ -n "$DISPLAY" ] && {
  alias -s {txt,md,norg,cs,ts,js,css,html}=nvim
  alias -s json=jless
  alias -s {log,cache}=lnav
  alias -s {png,gif,jpg,jpeg}=nsxiv
  alias -s pdf=zathura
}
