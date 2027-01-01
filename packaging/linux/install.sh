#!/bin/sh
# Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
# SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0
#
# Installs Renkatsu for the current user, as the installer does: the
# programs, their Python and their built-in content in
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
    rm -f "$bin/renkatsu" "$bin/renkatsu-player" "$bin/rk" "$apps/renkatsu.desktop" "$icons/renkatsu.png"
    rm -rf "$app"
    echo "Renkatsu is uninstalled. Projects, settings and packages were kept."
    exit 0
fi

mkdir -p "$bin" "$apps" "$icons" "$(dirname "$app")"
# Copied beside the old copy first, so a failed copy leaves it working.
rm -rf "$app.new"
mkdir -p "$app.new"
cp -R "$here/renkatsu" "$here/renkatsu-player" "$here/rk" "$here/python" "$here/renkatsu.png" "$here/LICENSE" "$here/README.md" "$here/LICENSES" "$app.new/"
# The vanilla character content of Koikatsu and AiComi, which the programs
# look for beside themselves. It comes packed, as small as it can be.
if [ -d "$here/content" ]; then
    cp -R "$here/content" "$app.new/content"
    echo "Unpacking the built-in characters..."
    "$app.new/rk" package install-builtin "$app.new/content"
fi
rm -rf "$app"
mv "$app.new" "$app"
# Links, so the programs find the python folder beside them.
ln -sf "$app/renkatsu" "$bin/renkatsu"
ln -sf "$app/renkatsu-player" "$bin/renkatsu-player"
ln -sf "$app/rk" "$bin/rk"
install -m 644 "$here/renkatsu.png" "$icons/renkatsu.png"
sed "s|^Exec=renkatsu|Exec=$app/renkatsu|" "$here/renkatsu.desktop" >"$apps/renkatsu.desktop"
command -v update-desktop-database >/dev/null && update-desktop-database "$apps" || true
echo "Renkatsu Studio is installed and in the application menu."
