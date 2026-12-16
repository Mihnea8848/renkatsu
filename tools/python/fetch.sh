#!/usr/bin/env bash
# Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
# SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0
#
# Downloads the Python that tools/python/python.toml pins, checks its
# SHA-256, and unpacks it into .python/ at the top of the main checkout,
# which all its worktrees share. Also writes .python/pyo3-config.txt: point
# the PYO3_CONFIG_FILE environment variable at it, and the build links that
# Python and no other. The script prints the line to use.
#
# Runs on Linux and in Git Bash on Windows. Downloads are kept in
# ~/.cache/renkatsu/python, so they are not downloaded again.

set -euo pipefail

here="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
pin="$here/tools/python/python.toml"
# The main checkout, also when run in a worktree.
root="$here"
if common="$(git -C "$here" rev-parse --path-format=absolute --git-common-dir 2>/dev/null)"; then
    root="$(dirname "$common")"
fi

case "$(uname -s)" in
    Linux) platform=linux-x86_64 ;;
    MINGW* | MSYS* | CYGWIN*) platform=windows-x86_64 ;;
    *) echo "fetch.sh: no Python is pinned for $(uname -s)" >&2; exit 1 ;;
esac

# `key = "value"` from the top of the pin file, or from a [section].
value() {
    awk -v section="$1" -v key="$2" '
        { sub(/\r$/, "") }
        /^\[/ { current = substr($0, 2, length($0) - 2); next }
        current == section && $1 == key { gsub(/"/, "", $3); print $3; exit }
    ' "$pin"
}

version="$(value "" version)"
release="$(value "" release)"
asset="$(value "$platform" asset)"
sha256="$(value "$platform" sha256)"
url="https://github.com/astral-sh/python-build-standalone/releases/download/$release/$asset"

dest="$root/.python/$platform"
stamp="$version+$release"
if [ -f "$dest/STAMP" ] && [ "$(cat "$dest/STAMP")" = "$stamp" ]; then
    echo "Python $version is already in $dest"
else
    cache="${XDG_CACHE_HOME:-$HOME/.cache}/renkatsu/python"
    mkdir -p "$cache"
    if [ ! -f "$cache/$asset" ]; then
        echo "Downloading $asset"
        curl -fL --retry 3 -o "$cache/$asset.part" "$url"
        mv "$cache/$asset.part" "$cache/$asset"
    fi
    echo "$sha256  $cache/$asset" | sha256sum -c --quiet - || {
        echo "fetch.sh: $asset does not match its pinned SHA-256; deleted it" >&2
        rm -f "$cache/$asset"
        exit 1
    }
    rm -rf "$dest"
    mkdir -p "$dest"
    tar -xzf "$cache/$asset" -C "$dest"
    echo "$stamp" > "$dest/STAMP"
    echo "Python $version is in $dest"
fi

# PyO3's build settings for this Python.
home="$dest/python"
config="$root/.python/pyo3-config.txt"
if [ "$platform" = windows-x86_64 ]; then
    home="$(cygpath -m "$home")"
    config="$(cygpath -m "$config")"
    lib_name=python312
    lib_dir="$home/libs"
    executable="$home/python.exe"
else
    lib_name=python3.12
    lib_dir="$home/lib"
    executable="$home/bin/python3"
fi
cat > "$config" <<CONFIG
implementation=CPython
version=${version%.*}
shared=true
abi3=false
lib_name=$lib_name
lib_dir=$lib_dir
executable=$executable
pointer_width=64
build_flags=
suppress_build_script_link_lines=false
CONFIG
echo "$home" > "$root/.python/HOME"

if [ "${PYO3_CONFIG_FILE:-}" != "$config" ]; then
    echo
    echo "Builds need PYO3_CONFIG_FILE=$config"
    echo "For example in .cargo/config.toml at the top of the checkout:"
    echo
    echo "    [env]"
    echo "    PYO3_CONFIG_FILE = \"$config\""
fi
