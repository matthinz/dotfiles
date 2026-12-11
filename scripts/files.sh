#!/usr/bin/env bash

set -euo pipefail

FILES_DIR=files
INSTALLER_SUFFIX=.install.sh

IFS=$'\n'

function install_file {
  FILE="$1"; shift
  SOURCE_FILE="${FILES_DIR}/${FILE}"
  DEST_FILE="${HOME}/${FILE}"
  ABS_SOURCE="$(cd "$(dirname "$SOURCE_FILE")" && pwd)/$(basename "$SOURCE_FILE")"

  if [ -L "$DEST_FILE" ]; then
    rm "$DEST_FILE"
  elif [ -f "$DEST_FILE" ]; then

    EXISTING_MD5=$(md5sum "$DEST_FILE" |  awk '{ print $1 }')
    NEW_MD5=$(md5sum "$SOURCE_FILE" | awk '{ print $1 }')

    if [ "$NEW_MD5" != "$EXISTING_MD5" ]; then
      BACKUP_FILE="$DEST_FILE.$(date +%Y%m%d%H%M%S).bak"
      echo "Back up existing file: $DEST_FILE -> $BACKUP_FILE"
      mv "$DEST_FILE" "$BACKUP_FILE"
    else
      rm "$DEST_FILE"
    fi
  fi

  mkdir -p "$(dirname "$DEST_FILE")"

  echo "$ABS_SOURCE -> $DEST_FILE"
  ln -s "$ABS_SOURCE" "$DEST_FILE"

  INSTALL_SCRIPT="${SOURCE_FILE}${INSTALLER_SUFFIX}"
  if test -f "$INSTALL_SCRIPT"; then
    echo "Executing install script $INSTALL_SCRIPT"
    source "$INSTALL_SCRIPT" "$DEST_FILE"
  fi
}

for f in $(find -L $FILES_DIR -type f | sed "s#^${FILES_DIR}/##")
do
  if [[ "$f" == *.install.sh ]]; then
    # This is an installer. Ignore.
    continue
  fi

  install_file "$f"
done
