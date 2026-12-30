#!/usr/bin/env bash
# Build a private test ZIP from an actual handheld capture and the official tools.
set -euo pipefail
if [[ $# != 2 || ! -f "$1" || ! -f "$2/tools/build_release.py" ]]; then
    echo "Usage: scripts/portmaster-preview.sh /path/to/handheld.png /path/to/PortMaster-MV-New" >&2
    exit 2
fi
capture=$(cd "$(dirname "$1")" && pwd -P)/$(basename "$1")
upstream=$(cd "$2" && pwd -P)
cd "$(dirname "$0")/.."
mkdir -p .work
preview=$(mktemp -d .work/portmaster-preview.XXXXXXXX)
port="$preview/ports/openfayth"
mkdir -p "$port" "$preview/releases"
cp -R "$upstream/tools" "$upstream/SOURCE_SETUP.txt" "$preview/"
cp -R portmaster/openfayth portmaster/{OpenFayth.sh,README.md,port.json} "$port/"
sed 's|./openfayth/cover.png|./openfayth/screenshot.jpg|' portmaster/gameinfo.xml > "$port/gameinfo.xml"
dimensions=$(sips -g pixelWidth -g pixelHeight "$capture" | awk '/pixel(Width|Height)/ {print $2}')
if [[ "$dimensions" != $'640\n480' ]]; then
    echo "Use an original 640x480 device screenshot." >&2
    exit 1
fi
for quality in 90 85 80 75 70 65 60 55 50; do
    sips -s format jpeg -s formatOptions "$quality" "$capture" --out "$port/screenshot.jpg" >/dev/null
    if [[ $(wc -c < "$port/screenshot.jpg") -lt 100000 ]]; then break; fi
done
if [[ $(wc -c < "$port/screenshot.jpg") -ge 100000 ]]; then
    echo "Could not fit the screenshot under 100 KB." >&2
    exit 1
fi
(
    cd "$preview"
    python3 tools/build_release.py --quick-build openfayth
    unzip -tq releases/openfayth.zip
    unzip -p releases/openfayth.zip openfayth/screenshot.jpg | cmp - ports/openfayth/screenshot.jpg
)
echo "Private test ZIP at $preview/releases/openfayth.zip"
