#!/usr/bin/env bash
#
# Bring this machine up to date with the repo.
# DRY_RUN=1 prints what would change without changing anything.

set -euo pipefail

cd "$(dirname "$0")/.."

export DRY_RUN="${DRY_RUN:-0}"
DOTFILES_CHANGES="$(mktemp)"
export DOTFILES_CHANGES
trap 'rm -f "$DOTFILES_CHANGES"' EXIT

scripts/files.sh
if [ "$(uname -s)" = "Darwin" ]; then
  scripts/macos.sh
  scripts/brew.sh
fi
scripts/git.sh

COUNT="$(wc -l < "$DOTFILES_CHANGES" | tr -d ' ')"
if [ "$COUNT" = "0" ]; then
  echo "Up to date: nothing to do."
elif [ "$DRY_RUN" = "1" ]; then
  echo "$COUNT change(s) pending. Run \`make install\` to apply."
else
  echo "Applied $COUNT change(s)."
fi
