#!/usr/bin/env bash
#
# Symlink every file tracked under files/ into $HOME.
#
# - Links that already point at the repo are left alone.
# - An existing file with different contents is backed up first.
# - A file's `<name>.install.sh` runs when its link is created or changed.
# - Links for files that were removed from the repo since the last install
#   are deleted (tracked in a manifest under ~/.local/state/dotfiles).

set -euo pipefail

cd "$(dirname "$0")/.."
source scripts/lib.sh

FILES_DIR="$PWD/files"
INSTALLER_SUFFIX=.install.sh
STATE_DIR="${XDG_STATE_HOME:-$HOME/.local/state}/dotfiles"
MANIFEST="$STATE_DIR/manifest"
MADE_DIRS=""

function install_file {
  local rel="$1"
  local src="$FILES_DIR/$rel"
  local dest="$HOME/$rel"

  if [ -L "$dest" ] && [ "$(readlink "$dest")" = "$src" ]; then
    return 0
  fi

  if [ -L "$dest" ]; then
    run rm "$dest"
  elif [ -e "$dest" ]; then
    if cmp -s "$src" "$dest"; then
      run rm "$dest"
    else
      run mv "$dest" "$dest.$(date +%Y%m%d%H%M%S).bak"
    fi
  fi

  local dir; dir="$(dirname "$dest")"
  if [ ! -d "$dir" ] && ! grep -qxF "$dir" <<< "$MADE_DIRS"; then
    run mkdir -p "$dir"
    # In a dry run the directory is not really made, so remember it
    MADE_DIRS+="$dir"$'\n'
  fi

  run ln -s "$src" "$dest"

  if [ -f "$src$INSTALLER_SUFFIX" ]; then
    run bash "$src$INSTALLER_SUFFIX" "$dest"
  fi
}

# Only files tracked by git, so editor junk and local state are never linked.
CURRENT=""
while IFS= read -r -d '' path; do
  rel="${path#files/}"
  if [[ "$rel" == *"$INSTALLER_SUFFIX" ]]; then
    continue
  fi
  CURRENT+="$rel"$'\n'
done < <(git ls-files -z -- files)
CURRENT="$(printf '%s' "$CURRENT" | sort)"

while IFS= read -r rel; do
  install_file "$rel"
done <<< "$CURRENT"

# Remove links to files that have left the repo since the last install.
if [ -f "$MANIFEST" ]; then
  while IFS= read -r rel; do
    dest="$HOME/$rel"
    if [ -L "$dest" ] && [[ "$(readlink "$dest")" == "$FILES_DIR/"* ]]; then
      run rm "$dest"
    fi
  done < <(comm -23 "$MANIFEST" <(echo "$CURRENT"))
fi

if [ "$DRY_RUN" != "1" ]; then
  mkdir -p "$STATE_DIR"
  echo "$CURRENT" > "$MANIFEST"
fi
