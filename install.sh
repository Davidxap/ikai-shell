#!/usr/bin/env bash
# Installs IKAI from the folder this file is in (a clone of the repository, or the plugin folder that
# `omarchy plugin add` made). It says what it will do and asks first; nothing changes until you answer y.
set -uo pipefail
here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
omarchy="$HOME/.config/omarchy"

echo "IKAI 0.2.0-beta"
echo
echo "This will write, under $omarchy:"
echo "  - bar/modules, themes/ito-verse and plugins/ito.* (copied from this folder; the running shell loads them as code)"
echo "  - shell.ito.json and the ito.bar marker, only if they are missing (your own files are left alone)"
echo "and also:"
echo "  - $HOME/.config/ito/repo, which remembers where this folder is"
echo "  - restart the shell once if it is running"
echo "It keeps your IKAI settings and the shell you use now (go back from the Setup page or scripts/shell-switch)."
echo "It does not use sudo, does not download anything, and does not switch shells until you say so."
echo

missing=()
for tool in rsync jq python3; do command -v "$tool" >/dev/null 2>&1 || missing+=("$tool"); done
if ((${#missing[@]})); then
  echo "Missing: ${missing[*]}. Install them with your package manager and run this again."
  read -rp "Press Enter to close. " _
  exit 1
fi

read -rp "Install IKAI? [y/N] " answer
if [[ ! $answer =~ ^[Yy] ]]; then
  echo "Nothing was changed."
  read -rp "Press Enter to close. " _
  exit 0
fi

mkdir -p "$HOME/.config/ito" && printf '%s\n' "$here" > "$HOME/.config/ito/repo"
"$here/scripts/deploy.sh" || { echo "The install failed; nothing else was changed."; read -rp "Press Enter to close. " _; exit 1; }
echo
echo "Installed."
read -rp "Switch to IKAI now? [y/N] " answer
if [[ $answer =~ ^[Yy] ]]; then
  "$here/scripts/shell-switch" ito
else
  echo "Whenever you want: $here/scripts/shell-switch ito"
fi
echo
echo "Then click the seal in the middle of the bar to open the Control Centre."
read -rp "Press Enter to close. " _
