#!/bin/bash
set -eu
cd "$(dirname "$0")"
choose() {
    osascript -e "POSIX path of (choose $1 with prompt \"$2\")"
}
if [ "$#" -eq 0 ]; then
    image=$(choose file "Select your European Final Fantasy X PS2 ISO or CHD.") || exit 0
    ports=$(choose folder "Select the roms/ports folder on your handheld or SD card.") || exit 0
    set -- "$image" "$ports"
fi
if scripts/prepare.sh "$@"; then
    osascript -e 'display dialog "OpenFayth is ready. Refresh the games list and select Final Fantasy X under Ports." buttons {"OK"} default button 1'
else
    osascript -e 'display alert "OpenFayth setup stopped" message "See the last message in Terminal for the failed step and how to retry."'
    exit 1
fi
