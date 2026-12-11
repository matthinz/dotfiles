# Shared helpers for the install scripts. Source this file; do not run it.
#
# DRY_RUN=1 makes `run` print commands instead of running them.
# DOTFILES_CHANGES, when set, names a file that gets one line per change,
# so install.sh can report whether anything needed doing.

DRY_RUN="${DRY_RUN:-0}"

# Run a command (or, in dry-run mode, only print it) and record it as a change.
function run {
  if [ -n "${DOTFILES_CHANGES:-}" ]; then
    echo "$*" >> "$DOTFILES_CHANGES"
  fi

  if [ "$DRY_RUN" = "1" ]; then
    printf 'would run:'
    printf ' %q' "$@"
    printf '\n'
  else
    printf '+'
    printf ' %q' "$@"
    printf '\n'
    "$@"
  fi
}
