#!/usr/bin/env bash
# Private installation on a mounted card using a local disc image.
set -euo pipefail
if [[ $# != 2 || ! -d "$2" ]]; then
    echo "Usage: scripts/prepare.sh /path/to/European.iso /path/to/roms/ports" >&2
    exit 2
fi
source_image="$(python3 -c 'import pathlib,sys; print(pathlib.Path(sys.argv[1]).resolve(strict=True))' "$1")"
ports="$(cd "$2" && pwd)"
cd "$(dirname "$0")/.."
game="$ports/openfayth"
launcher="$ports/OpenFayth.sh"
if [[ -e "$launcher" || -e "$game" ]]; then
    echo "OpenFayth already exists in $ports. Keep your existing installation and saves." >&2
    exit 1
fi
if [[ "${FFX_USE_EXISTING_BUILD:-0}" == 1 ]]; then
    [[ "$source_image" == "$(cut -c67- .work/disc.sha256)" ]]
    shasum -a 256 -c .work/disc.sha256
    python3 .work/OpenFayth/tools/generate.py --check-iso "$source_image"
else
    scripts/build.sh "$source_image"
fi
iso=$(cut -c67- .work/disc.sha256)
binary=.work/OpenFayth/dist/handheld/ffx-play
disc_hash=$(cut -c1-64 .work/disc.sha256)
staging=$(mktemp -d "$ports/.openfayth.XXXXXXXX")
cp -R portmaster/openfayth "$staging/openfayth"
cp portmaster/{README.md,cover.png,gameinfo.xml,port.json} "$staging/openfayth/"
cp "$binary" "$staging/openfayth/ffx-play"
cp "$iso" "$staging/openfayth/game.iso"
cp portmaster/OpenFayth.sh "$staging/"
(
    cd "$staging/openfayth"
    echo "$disc_hash  game.iso" | shasum -a 256 -c -
)
cmp "$binary" "$staging/openfayth/ffx-play"
chmod +x "$staging/openfayth/ffx-play" "$staging/OpenFayth.sh"
mv -n "$staging/openfayth" "$game"
mv -n "$staging/OpenFayth.sh" "$launcher"
rmdir "$staging"
echo "Installed privately in $ports"
