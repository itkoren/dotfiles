#!/bin/bash
# chezmoi runs this before every command that reads the source state, including
# `chezmoi diff` and `chezmoi status`. It must be silent and quick when there is
# nothing to install, and must never wait for input in an unattended run.
set -euo pipefail

# Background jobs start with a minimal PATH
export PATH="/opt/homebrew/bin:/usr/local/bin:$PATH"

missing=()
[ -d "/Applications/1Password.app" ] || missing+=("1password")
command -v op >/dev/null 2>&1 || missing+=("1password-cli")
command -v delta >/dev/null 2>&1 || missing+=("git-delta")
command -v age >/dev/null 2>&1 || missing+=("age")

if [ ${#missing[@]} -eq 0 ]; then
    exit 0
fi

if [ -n "${DOTFILES_UNATTENDED:-}" ]; then
    echo "Not installed, run 'chezmoi apply' at this machine: ${missing[*]}" >&2
    exit 0
fi

# Keep stdout clean, because chezmoi commands such as `chezmoi cat` write to it
for prerequisite in "${missing[@]}"; do
    case "$prerequisite" in
    1password | 1password-cli) brew install --cask "$prerequisite" >&2 ;;
    *) brew install "$prerequisite" >&2 ;;
    esac
done

# Signing in to 1Password is only needed right after it was installed
case " ${missing[*]} " in
*" 1password "* | *" 1password-cli "*) ;;
*) exit 0 ;;
esac

cat >&2 <<'EOF'
***************************************************************************
**** 1Password will now open.                                          ****
**** Please log into all accounts and set the following:               ****
**** - Settings>Security>Unlock activate Touch ID                      ****
**** - Settings>Security>Unlock activate Apple Watch                   ****
**** - Settings>Developer>CLI activate Integrate with 1Password CLI    ****
**** - Settings>Developer>SSH Agent Set up the SSH Agent               ****
***************************************************************************
EOF
open "/Applications/1Password.app"
if { : </dev/tty; } 2>/dev/null; then
    read -p "Press any key to continue." -n 1 -r </dev/tty
    echo >&2
fi
