#!/bin/bash
# Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
# SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0
#
# Takes CharaStudio reference captures without showing anything: starts it on
# a hidden 1920x1080 screen (gamescope, headless backend, no scaling), where
# the capture plugin works through a list of UserData/renkatsu, waits for
# out/done.txt there, then makes sure every process it started is gone.
# Builds nothing and never goes through Steam; the plugin
# (Renkatsu.ReferenceCapture.dll) must be installed.
#
# Usage: run-hidden.sh <list, such as joints.txt> [time limit in seconds, 600 without it]
# Settings: KOIKATSU_DIR     the game folder (~/Games/Koikatsu)
#           KOIKATSU_COMPAT  its Proton prefix folder (under Steam's compatdata)
#           PROTONPATH       the Proton to use (proton-cachyos-slr)
#           KOIKATSU_SOUND=1 keep the game's sound (muted without it)
# Exit status: 0 when done.txt says ok, 1 otherwise.

set -u

if [ "${1:-}" = "--inner" ]; then
    # Runs inside the hidden gamescope: the game itself, through umu.
    cd "$KOIKATSU_DIR" || exit 1
    exec umu-run ./CharaStudio.exe
fi

list=${1:?which list of UserData/renkatsu?}
limit=${2:-600}
export KOIKATSU_DIR=${KOIKATSU_DIR:-$HOME/Games/Koikatsu}
export STEAM_COMPAT_DATA_PATH=${KOIKATSU_COMPAT:-$HOME/.local/share/Steam/steamapps/compatdata/2757529741}
export WINEPREFIX=$STEAM_COMPAT_DATA_PATH/pfx
export PROTONPATH=${PROTONPATH:-/usr/share/steam/compatibilitytools.d/proton-cachyos-slr}
export GAMEID=umu-2757529741 UMU_RUNTIME_UPDATE=0
# winhttp: BepInEx's loader. The sound drivers are switched off so a hidden
# run stays silent.
export WINEDLLOVERRIDES="winhttp=n,b"
[ "${KOIKATSU_SOUND:-0}" = "1" ] || WINEDLLOVERRIDES="$WINEDLLOVERRIDES;winepulse.drv=d;winealsa.drv=d"
# No OpenXR runtime: with one (WiVRn) the game hangs at start.
export XR_RUNTIME_JSON=/nonexistent/renkatsu-no-openxr.json
export RENKATSU_CAPTURE_LIST=$list
# Every process of this run inherits this mark; it is how the clean-up
# finds them, and only them.
export RENKATSU_CAPTURE_RUN="$$-$(date +%s%N)"

out=$KOIKATSU_DIR/UserData/renkatsu/out
logs=${TMPDIR:-/tmp}/renkatsu-koikatsu-capture
mkdir -p "$out" "$logs"

[ -f "$KOIKATSU_DIR/BepInEx/plugins/Renkatsu.ReferenceCapture.dll" ] || { echo "the capture plugin is not installed"; exit 1; }
[ -f "$KOIKATSU_DIR/UserData/renkatsu/$list" ] || { echo "no list $list"; exit 1; }
[ -d "$WINEPREFIX" ] || { echo "no Proton prefix at $WINEPREFIX"; exit 1; }
if pgrep -x 'CharaStudio.exe|Koikatu.exe' >/dev/null; then
    echo "Koikatsu is already running; close it first"
    exit 1
fi

ours() {
    local p
    for p in /proc/[0-9]*; do
        [ "${p#/proc/}" = "$$" ] && continue
        { tr '\0' '\n' < "$p/environ"; } 2>/dev/null | grep -qxF "RENKATSU_CAPTURE_RUN=$RENKATSU_CAPTURE_RUN" && echo "${p#/proc/}"
    done
}

cleanup() {
    local pids
    pids=$(ours)
    [ -z "$pids" ] && return
    echo "stopping what is left of the run: $(echo $pids)"
    kill -TERM $pids 2>/dev/null
    for _ in $(seq 10); do
        sleep 1
        pids=$(ours)
        [ -z "$pids" ] && return
    done
    kill -KILL $pids 2>/dev/null
    sleep 1
}
trap 'cleanup; exit 1' INT TERM

rm -f "$out/done.txt"
echo "starting CharaStudio on a hidden screen (logs in $logs)"
env -u WAYLAND_DISPLAY -u DISPLAY gamescope --backend headless -W 1920 -H 1080 -w 1920 -h 1080 \
    -- "$(realpath "$0")" --inner > "$logs/game.log" 2>&1 &
gamescope=$!
# No job notices: gamescope may crash when it is stopped, which is harmless.
disown "$gamescope"

start=$SECONDS
while [ $((SECONDS - start)) -lt "$limit" ] && [ ! -f "$out/done.txt" ] && kill -0 "$gamescope" 2>/dev/null; do
    sleep 2
done

if [ -f "$out/done.txt" ]; then
    # The pictures are written; the game's own quit never ends the
    # process, so it is stopped after a short moment.
    for _ in $(seq 3); do
        [ -z "$(ours)" ] && break
        sleep 1
    done
fi
cleanup

if [ -f "$out/done.txt" ]; then
    echo "finished after $((SECONDS - start)) s: $(tr '\n' ' ' < "$out/done.txt")"
    [ "$(head -1 "$out/done.txt")" = "ok" ]
else
    echo "no done.txt after $((SECONDS - start)) s; see $logs/game.log and $KOIKATSU_DIR/BepInEx/LogOutput.log"
    exit 1
fi
