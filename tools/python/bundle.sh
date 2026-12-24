#!/usr/bin/env bash
# Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
# SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0
#
# Copies the Python that fetch.sh unpacked into a release folder, beside
# the programs, without what a game never uses: the python program itself,
# headers, Tcl/Tk and tkinter, IDLE, pip and the test modules.
#
#   tools/python/bundle.sh DEST
#
# DEST/python holds Python's library and standard library; the programs
# find it there (crates/rk-script/src/py.rs, python_home). On Windows the
# DLLs a program loads at start go in DEST itself, beside the programs.
# Python's licence stays in the python folder.
set -euo pipefail

dest="${1:?usage: tools/python/bundle.sh DEST}"
config="${PYO3_CONFIG_FILE:?set PYO3_CONFIG_FILE as tools/python/fetch.sh says}"
src="$(tr -d '\r\n' <"$(dirname "$config")/HOME")"

case "$(uname -s)" in
    Linux) platform=linux ;;
    MINGW* | MSYS* | CYGWIN*) platform=windows ;;
    *) echo "bundle.sh: no Python is pinned for $(uname -s)" >&2; exit 1 ;;
esac

mkdir -p "$dest"
rm -rf "$dest/python"
cp -R "$src" "$dest/python"
cd "$dest/python"

if [ "$platform" = linux ]; then
    stdlib=lib/python3.12
    rm -rf bin include share lib/pkgconfig lib/itcl* lib/tcl* lib/libtcl* \
        lib/libpython3.so lib/libpython3.12.so \
        "$stdlib"/config-3.12-* \
        "$stdlib"/lib-dynload/_tkinter.* "$stdlib"/lib-dynload/_xxtestfuzz.* \
        "$stdlib"/lib-dynload/xxsubtype.*
else
    stdlib=Lib
    # Windows looks for a program's DLLs beside it.
    mv python3.dll python312.dll vcruntime140.dll vcruntime140_1.dll ..
    rm -rf python.exe pythonw.exe Scripts include libs tcl \
        DLLs/_tkinter.pyd DLLs/tcl86t.dll DLLs/tk86t.dll DLLs/_test*.pyd DLLs/_ctypes_test.pyd
fi

rm -rf "$stdlib"/idlelib "$stdlib"/tkinter "$stdlib"/turtledemo "$stdlib"/turtle.py \
    "$stdlib"/__pycache__/turtle.* "$stdlib"/ensurepip "$stdlib"/test \
    "$stdlib"/site-packages/pip "$stdlib"/site-packages/pip-*

echo "Python bundled in $dest/python ($(du -sh . | cut -f1))"
