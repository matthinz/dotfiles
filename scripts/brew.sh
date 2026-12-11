#!/usr/bin/env bash

set -euo pipefail

if ! command -v brew > /dev/null 2>&1; then
  /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
  # Put the new brew on PATH for the rest of this script
  for BREW in /opt/homebrew/bin/brew /usr/local/bin/brew; do
    [ -x "$BREW" ] && eval "$("$BREW" shellenv)" && break
  done
fi

function brew_install {
  PACKAGE=$1; shift
  if brew list $PACKAGE > /dev/null 2>&1; then
    echo "$PACKAGE is already installed."
  else
    brew install $PACKAGE
  fi
}

brew_install asdf
brew_install choosy
brew_install diff-so-fancy
brew_install ffmpeg
brew_install ghostty
brew_install git
brew_install git-lfs
brew_install pandoc
brew_install rclone
brew_install rectangle
brew_install starship
brew_install the_silver_searcher
brew_install zsh-completions
