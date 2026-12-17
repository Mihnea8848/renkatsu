#!/bin/sh
# Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
# SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0
#
# Installs Renkatsu for the current user, as the installer does: the
# programs, their built-in content and the licences in
# ~/.local/share/renkatsu/app, links to the programs in ~/.local/bin, and
# Renkatsu Studio in the application menu. Run it again to update, or with
# --uninstall to remove it. Nothing outside the home folder is touched.
set -eu
here="$(dirname "$(readlink -f "$0")")"
bin="$HOME/.local/bin"
data="${XDG_DATA_HOME:-$HOME/.local/share}"
app="$data/renkatsu/app"
apps="$data/applications"
icons="$data/icons/hicolor/256x256/apps"

if [ "${1:-}" = "--uninstall" ]; then
    rm -f "$bin/renkatsu" "$bin/rk" "$apps/renkatsu.desktop" "$icons/renkatsu.png"
    rm -rf "$app"
    echo "Renkatsu is uninstalled. Projects, settings and packages were kept."
    exit 0
fi

mkdir -p "$bin" "$apps" "$icons" "$app"
install -m 755 "$here/renkatsu" "$here/rk" "$app/"
install -m 644 "$here/renkatsu.png" "$here/LICENSE" "$here/README.md" "$app/"
cp -R "$here/LICENSES" "$app/"
# The vanilla character content of Koikatsu and AiComi, which the programs
# look for beside themselves. The new version takes the place of the old one.
if [ -d "$here/content" ]; then
    rm -rf "$app/content"
    cp -R "$here/content" "$app/content"
    # It comes packed, as small as it can be.
    echo "Unpacking the built-in characters..."
    "$app/rk" package install-builtin "$app/content"
fi
ln -sf "$app/renkatsu" "$bin/renkatsu"
ln -sf "$app/rk" "$bin/rk"
install -m 644 "$here/renkatsu.png" "$icons/renkatsu.png"
sed "s|^Exec=renkatsu|Exec=$app/renkatsu|" "$here/renkatsu.desktop" >"$apps/renkatsu.desktop"
command -v update-desktop-database >/dev/null && update-desktop-database "$apps" || true
echo "Renkatsu Studio is installed and in the application menu."
