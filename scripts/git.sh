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

# Use `less` as a pager for some commands
set_git pager.diff less
set_git pager.log less
set_git pager.reflog less
set_git pager.show less

# Use `main` as the default branch
set_git init.defaultBranch main

# Use opendiff (FileMerge) for diffs
set_git merge.tool opendiff
