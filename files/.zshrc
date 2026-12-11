# .zshrc is evaluated for interactive shells. It is loaded
# _after_ .zprofile

# Preserve history
HISTFILE=~/.zsh_history
HISTSIZE=10000
SAVEHIST=10000
setopt INC_APPEND_HISTORY # Write to history immediately

# Use Up + Down arrows to search history
bindkey "^[[A" history-beginning-search-backward
bindkey "^[[B" history-beginning-search-forward

# Home + End move to beginning / end of line
bindkey '^[[H' beginning-of-line
bindkey '^[[F' end-of-line

# Case-insensitive completion
zstyle ':completion:*' matcher-list 'm:{[:lower:][:upper:]}={[:upper:][:lower:]}' 'r:|=*' 'l:|=* r:|=*'

# Git autocomplete
zstyle ':completion:*:*:git:*' script ~/.zsh/git-completion.bash
fpath=(~/.zsh $fpath)

export EDITOR=vim
export PAGER=
export PATH=${HOME}/bin:${HOME}/.local/bin:$PATH

LOCAL_ZSHRC=~/.zshrc.local
[ -f $LOCAL_ZSHRC ] && source $LOCAL_ZSHRC

if type brew &>/dev/null; then
  fpath=("$(brew --prefix)/share/zsh-completions" $fpath)
fi

# Init completion once, after every fpath change above (incl. .zshrc.local)
autoload -Uz compinit && compinit

# diff-so-fancy
if type diff-so-fancy &>/dev/null; then
  git config --global core.pager "diff-so-fancy | less --tabs=4 -RFX"
  git config --global interactive.diffFilter "diff-so-fancy --patch"
fi

# Retain colors when piping to less
export LESS="-R --quit-if-one-screen --no-init"

# https://starship.rs/
which starship > /dev/null 2>&1 && eval "$(starship init zsh)"

# Aliases
alias dcr="docker compose run --quiet --rm"

# Claude mouse support extremely questionable
export CLAUDE_CODE_DISABLE_MOUSE=1

if ! which code > /dev/null 2>&1; then
  if which codium > /dev/null 2>&1; then
    alias code=codium
  fi
fi