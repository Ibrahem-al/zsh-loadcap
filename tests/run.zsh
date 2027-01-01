#!/usr/bin/env zsh
# zsh -f tests/run.zsh: types into a real interactive zsh and checks what Tab and the widget make of it.
# Uses the `loadcap` in $PATH if TEST_REAL is set, otherwise the stand-in in tests/bin.
emulate -L zsh
zmodload zsh/zpty
root=${0:A:h:h}
integer bad=0

type_in() {  # $1: keys, result in $screen
  local chunk
  screen=
  zpty -b shell "TERM=dumb zsh -f -i"
  zpty -w shell "PS1='> '; ZDOTDIR=\$TMPPREFIX; cd ${(q)root}"
  [[ -n $TEST_REAL ]] || zpty -w shell "path=(${(q)root}/tests/bin \$path)"
  if [[ $order == after ]]; then
    zpty -w shell "autoload -Uz compinit; compinit -D -u; source ${(q)root}/zsh-loadcap.plugin.zsh"
  else
    zpty -w shell "source ${(q)root}/zsh-loadcap.plugin.zsh; autoload -Uz compinit; compinit -D -u"
  fi
  zpty -w shell "setopt no_beep no_always_last_prompt; LISTMAX=0; bindkey '^Xl' loadcap-toggle; bindkey '^I' complete-word; print REA''DY"
  local -i i
  for (( i = 0; i < 100; i++ )); do
    zpty -r -t shell chunk && screen+=$chunk
    [[ $screen == *READY* ]] && break
    sleep 0.05
  done
  sleep 0.2; while zpty -r -t shell chunk; do :; done
  screen=
  zpty -w -n shell "$1"
  for (( i = 0; i < ${TEST_WAIT:-15}; i++ )); do
    sleep 0.1
    while zpty -r -t shell chunk; do screen+=$chunk; done
  done
  zpty -d shell
}

expect() {  # name, keys, texts that must appear; a text with ! in front must not
  local name=$1 want; type_in $2; shift 2
  for want in "$@"; do
    if [[ $want == !* ]]; then
      [[ $screen != *${want#!}* ]] && continue
    else
      [[ $screen == *$want* ]] && continue
    fi
    print -r -- "FAILED $name ($order): $want"; print -r -- "${(V)screen}"; bad+=1; return
  done
  print -r -- "ok $name ($order)"
}

for order in before after; do
  expect 'commands' $'loadcap s\t\t' status 'machine, caps'
  expect 'options of run' $'loadcap run --ma\t\t' --max-wait --max-ram
done
expect 'one command' $'loadcap stat\t' 'loadcap status'
expect 'a job by its label' $'loadcap pause j_\t\t' j_aaa111 'cargo test: all' j_bbb222
expect 'the wrapped command' $'loadcap run --cpu 2 -- loadcap stat\t' '-- loadcap status'
expect 'choices' $'loadcap agents \t\t' install uninstall show
expect 'priority' $'loadcap run --priority \t\t' 'someone is waiting'
expect 'a value is typed' $'loadcap run --slot \t' '--slot' '!--slot -- '
expect 'widget adds' $'make -j4\C-xl' 'loadcap run -- make -j4'
expect 'widget removes' $'make -j4\C-xl\C-xl\C-e;echo A\'\'B\C-m' AB '!loadcap: '
print -- "$bad failed"
exit $(( bad > 0 ))
