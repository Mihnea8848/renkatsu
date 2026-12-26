#!/usr/bin/env bash
# Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
# SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0
#
# Installs Renkatsu with a finished setup into a home of its own, starts
# what was installed, installs it again and removes it.
#
#   packaging/linux/check-setup.sh SETUP
set -euo pipefail

setup="$(realpath "${1:?usage: check-setup.sh SETUP}")"
check="$(realpath "$(dirname "$0")/../check")"
HOME="$(mktemp -d)"
export HOME
unset XDG_DATA_HOME XDG_CONFIG_HOME
trap 'rm -rf "$HOME"' EXIT
app="$HOME/.local/share/renkatsu/app"

icon="$HOME/.local/share/icons/hicolor/256x256/apps/renkatsu.png"
mkdir -p "$(dirname "$icon")" "$HOME/.config/renkatsu"
echo "an earlier icon" >"$icon"
echo 'mascot = "renka"' >"$HOME/.config/renkatsu/studio.toml"

"$setup" --silent
cmp "$icon" "$check/../../crates/rk-installer/assets/icons/renka-eye.png"
"$HOME/.local/bin/rk" python --bundled
"$HOME/.local/bin/renkatsu-player" --project "$check" --headless --trust-once
test -f "$HOME/.local/share/applications/renkatsu.desktop"

touch "$app/kept.txt"
"$setup" --silent
"$app/uninstall.sh"
if [ "$(ls -A "$app")" != kept.txt ] || [ -L "$HOME/.local/bin/renkatsu" ] || [ -e "$icon" ]; then
    echo "not removed cleanly:"
    find "$app" "$HOME/.local/bin"
    exit 1
fi
