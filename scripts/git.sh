#!/usr/bin/env bash
#
# Global git config. Each value is written only when it differs.

set -euo pipefail

cd "$(dirname "$0")/.."
source scripts/lib.sh

# set_git <key> <value>
function set_git {
  local key="$1" value="$2"
  if [ "$(git config --global --get-all "$key" 2>/dev/null || true)" != "$value" ]; then
    run git config --replace-all --global "$key" "$value"
  fi
}

# unset_git <key>
function unset_git {
  local key="$1"
  if git config --global --get-all "$key" > /dev/null 2>&1; then
    run git config --global --unset-all "$key"
  fi
}

# Use diff-so-fancy for diff, log and show (brew.sh installs it first).
# A pager.<command> setting would override core.pager, so make sure none is set.
if command -v diff-so-fancy > /dev/null 2>&1; then
  set_git core.pager "diff-so-fancy | less --tabs=4 -RFX"
  set_git interactive.diffFilter "diff-so-fancy --patch"
  unset_git pager.diff
  unset_git pager.log
  unset_git pager.show
fi

# Plain `less` for reflog
set_git pager.reflog less

# Use `main` as the default branch
set_git init.defaultBranch main

# Use opendiff (FileMerge) for diffs
set_git merge.tool opendiff
