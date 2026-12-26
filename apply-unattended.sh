#!/bin/bash
#
# Apply the ordinary config files without ever asking a question.
# A file that was edited on this machine is left as it is and reported.
# Extra arguments are passed on to `chezmoi apply`, for example --dry-run.
#
# Exit codes: 0 = everything applied, 3 = edited files were skipped,
#             anything else = a real failure

export DOTFILES_UNATTENDED=1

# A scheduled run starts with a short PATH that leaves out Homebrew
PATH="$PATH:/opt/homebrew/bin:/usr/local/bin:/home/linuxbrew/.linuxbrew/bin"

if ! command -v chezmoi >/dev/null 2>&1; then
  echo "chezmoi is not installed." >&2
  exit 1
fi

if ! chezmoi apply --help 2>/dev/null | grep -q -e '--error-on-conflict'; then
  echo "This needs chezmoi 2.71 or later. Update it with: brew upgrade chezmoi" >&2
  exit 1
fi

errors="$(mktemp)" || exit 1
trap 'rm -f "$errors"' EXIT

# --error-on-conflict refuses to touch an edited file, and --keep-going applies the rest
chezmoi apply --no-tty --keep-going --error-on-conflict "$@" </dev/null 2>"$errors"
status=$?

# chezmoi reports an edited file only as "chezmoi: <file>: exit status 1"
conflict='^chezmoi: ([^:]+): exit status 1$'
skipped="$(sed -nE "s/$conflict/\1/p" "$errors")"
others="$(grep -vE "$conflict" "$errors")"

[ -z "$others" ] || printf '%s\n' "$others" >&2

if [ -n "$skipped" ]; then
  {
    echo "Skipped, because these files were changed or deleted on this machine:"
    printf '%s\n' "$skipped" | sed 's|^|  ~/|'
    echo "To see the difference:       chezmoi diff <file>"
    echo "To use the dotfiles version: chezmoi apply <file>"
  } >&2
  # A warning alone does not make chezmoi fail, but any other error does
  if [ "$status" -eq 1 ] && ! printf '%s\n' "$others" | grep '^chezmoi: ' | grep -qv '^chezmoi: warning: '; then
    exit 3
  fi
fi

exit "$status"
