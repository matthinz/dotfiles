#!/usr/bin/env bash
#
# Remux an AAC audio file in place (stream copy, no re-encode).
# Usage: ffmpeg_aac_to_aac.sh <file>

set -euo pipefail

INPUT="$1"

# Write next to the input, so the final mv is a rename on the same disk,
# and remove the temp file if ffmpeg fails.
TMP="$(mktemp "$(dirname "$INPUT")/.ffmpeg_aac_to_aac.XXXXXX")"
trap 'rm -f "$TMP"' EXIT

# -f ipod writes an .m4a container whatever the file is named
ffmpeg -y -i "$INPUT" -c copy -f ipod "$TMP"
# mktemp makes the file private (600); keep the original permissions
chmod "$(stat -f %Lp "$INPUT")" "$TMP"
mv "$TMP" "$INPUT"
