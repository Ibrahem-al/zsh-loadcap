# Tab completion for loadcap, and a widget that puts `loadcap run --` before a command.
0=${${ZERO:-${0:#$ZSH_ARGZERO}}:-${(%):-%N}}
0=${${(M)0:#/*}:-$PWD/$0}

if (( ${fpath[(Ie)${0:h}]} == 0 )); then
  fpath=("${0:h}" $fpath)
fi
# Loaded after compinit? Then register the completion here, otherwise compinit finds it.
if (( $+functions[compdef] )); then
  autoload -Uz _loadcap
  compdef _loadcap loadcap
fi

# Adds `loadcap run -- ` to the start of the line, or takes it away again.
# On an empty line it takes the last command from the history.
loadcap-toggle() {
  emulate -L zsh
  local prefix='loadcap run -- '
  [[ -n $BUFFER ]] || zle up-history
  if [[ $BUFFER == ${prefix}* ]]; then
    local -i at=$(( CURSOR - $#prefix ))
    BUFFER=${BUFFER#$prefix}
    CURSOR=$(( at < 0 ? 0 : at ))
  elif [[ -n $BUFFER ]]; then
    local -i at=$(( CURSOR + $#prefix ))
    BUFFER=$prefix$BUFFER
    CURSOR=$at
  fi
}
[[ -o zle ]] && zle -N loadcap-toggle
