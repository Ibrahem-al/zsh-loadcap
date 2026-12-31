# zsh-loadcap

Tab completion for [loadcap](https://github.com/Ibrahem-al/loadcap), the queue that lets builds and tests on one
computer wait for CPU and RAM, and a key that puts `loadcap run --` before the command you are typing.

```console
$ loadcap run --max<Tab>
--max-ram   -- end the command and everything it started when they use more
--max-wait  -- give up when the command has not started after this time

$ loadcap pause <Tab>
j_aaa111  -- cargo test: all
j_bbb222  -- web build
```

- Commands and options come from the `--help` of the loadcap you have, so they fit its version. The first Tab in a
  new shell takes a moment longer for that.
- `pause`, `resume`, `stop` and `cancel` offer the jobs that run or wait, with their labels.
- After `loadcap run --`, the command behind it completes as usual.

It needs loadcap 0.5.0 or newer. Without loadcap it does nothing.

## Install

| | |
|---|---|
| [antidote](https://github.com/mattmc3/antidote) | `Ibrahem-al/zsh-loadcap` in `~/.zsh_plugins.txt` |
| [zinit](https://github.com/zdharma-continuum/zinit) | `zinit light Ibrahem-al/zsh-loadcap` |
| [Oh My Zsh](https://ohmyz.sh) | the clone below into `${ZSH_CUSTOM:-~/.oh-my-zsh/custom}/plugins/zsh-loadcap`, then `zsh-loadcap` in `plugins=(...)` |
| By hand | the clone below, then `source ~/.zsh/zsh-loadcap/zsh-loadcap.plugin.zsh` in `~/.zshrc` |

```zsh
git clone https://github.com/Ibrahem-al/zsh-loadcap ~/.zsh/zsh-loadcap
```

## The key

No key is taken until you choose one. For Alt-L, add this to `~/.zshrc` after the plugin:

```zsh
bindkey '^[l' loadcap-toggle
```

It turns `make -j4 test` into `loadcap run -- make -j4 test`, and back again. On an empty line it takes the last command.
It only writes at the start of the line: in `cd web && npm test`, put `loadcap run --` before `npm` yourself.

## Tests

`zsh -f tests/run.zsh` types into a real interactive ZSH. It needs no loadcap.

Written with the help of Claude Code. Apache-2.0.
