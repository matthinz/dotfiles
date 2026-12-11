#!/usr/bin/env bash
#
# Install Homebrew and any missing packages. Installed packages are not
# upgraded; run `brew upgrade` for that.

set -euo pipefail

cd "$(dirname "$0")/.."
source scripts/lib.sh

PACKAGES=(
  asdf
  choosy
  diff-so-fancy
  ffmpeg
  ghostty
  git
  git-lfs
  pandoc
  rclone
  rectangle
  starship
  the_silver_searcher
  zsh-completions
)

if ! command -v brew > /dev/null 2>&1; then
  run /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"

  # Put the new brew on PATH for the rest of this script
  for BREW in /opt/homebrew/bin/brew /usr/local/bin/brew; do
    if [ -x "$BREW" ]; then
      eval "$("$BREW" shellenv)"
      break
    fi
  done
fi

if command -v brew > /dev/null 2>&1; then
  INSTALLED="$( (brew list -1 --formula; brew list -1 --cask) 2>/dev/null )"
else
  # Dry run on a machine without Homebrew: every package is missing.
  INSTALLED=""
fi

for PACKAGE in "${PACKAGES[@]}"; do
  if ! grep -qx "$PACKAGE" <<< "$INSTALLED"; then
    run brew install "$PACKAGE"
  fi
done
