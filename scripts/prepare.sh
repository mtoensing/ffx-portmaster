#!/usr/bin/env bash
# Prepare a private game on a mounted card or a mounted network share.
set -euo pipefail

if [[ $# != 2 || ! -f "$1" || ! -d "$2" ]]; then
    echo "Select a European PS2 ISO or CHD and the existing roms/ports folder." >&2
    exit 2
fi
for tool in python3 shasum; do
    command -v "$tool" >/dev/null || { echo "Install $tool and retry." >&2; exit 1; }
done
source_image=$(python3 -c 'import pathlib,sys; print(pathlib.Path(sys.argv[1]).resolve(strict=True))' "$1")
ports=$(cd "$2" && pwd -P)
cd "$(dirname "$0")/.."
game="$ports/openfayth"
launcher="$ports/OpenFayth.sh"
binary=.work/OpenFayth/dist/handheld/ffx-play
step="Checking the destination"
trap 'echo "Setup failed during $step. Check the message above and retry." >&2' ERR

echo "[1/5] Checking $ports"
if [[ -e "$game/ffx-play" || -L "$game" || -L "$launcher" ]]; then
    echo "OpenFayth is already installed. Choose another ports folder to keep your installation." >&2
    exit 1
fi
if [[ -e "$launcher" ]] && ! cmp -s portmaster/OpenFayth.sh "$launcher"; then
    echo "A different OpenFayth launcher exists. Use the matching version of the setup package." >&2
    exit 1
fi
if [[ ! -w "$ports" || ( -d "$game" && ! -w "$game" ) ]]; then
    echo "The destination is read-only. Check the SD card or network share permissions." >&2
    exit 1
fi

step="Checking the disc and preparing the ARM64 executable"
echo "[2/5] Checking the European disc and preparing OpenFayth"
if [[ -x "$binary" && -f .work/disc.sha256 && -f .work/build.sha256 && -f .work/scene-pacing && \
      -f .work/fast-recovery && "${FFX_FAST_RECOVERY:-0}" == "$(cat .work/fast-recovery)" && \
      "${FFX_SCENE_PACING:-0}" == "$(cat .work/scene-pacing)" && \
      "$source_image" == "$(cut -c67- .work/disc.sha256)" ]] && \
      shasum -a 256 -c .work/build.sha256 >/dev/null 2>&1 && \
      shasum -a 256 -c .work/disc.sha256 >/dev/null 2>&1; then
    echo "Reusing the verified local build."
else
    if ! docker info >/dev/null 2>&1; then
        echo "Start Docker Desktop and run setup again." >&2
        exit 1
    fi
    echo "Building locally. The first run may take a while. See .work/build.log for compiler output."
    scripts/build.sh "$source_image"
fi
iso=$(cut -c67- .work/disc.sha256)
disc_hash=$(cut -c1-64 .work/disc.sha256)
step="Copying the game"
echo "[3/5] Preparing the files for $game"
staging=$(mktemp -d "$ports/.openfayth.XXXXXXXX")
trap 'rm -rf -- "$staging"' EXIT
if [[ ! -d "$game" ]]; then
    cp -R portmaster/openfayth "$staging/openfayth"
    cp portmaster/{cover.png,gameinfo.xml,port.json} "$staging/openfayth/"
    cp portmaster/README.md "$staging/openfayth/openfayth.md"
else
    mkdir "$staging/openfayth"
fi
if [[ -f "$game/game.iso" ]]; then
    echo "Checking the disc already on the device."
    destination_iso="$game/game.iso"
else
    destination_iso="$staging/openfayth/game.iso"
    echo "Copying the disc image. This can take several minutes."
    cp "$iso" "$destination_iso"
fi
cp "$binary" "$staging/openfayth/ffx-play"
chmod +x "$staging/openfayth/ffx-play"
step="Verifying the copied files"
echo "[4/5] Verifying the disc and executable"
if [[ "$(shasum -a 256 "$destination_iso" | cut -c1-64)" != "$disc_hash" ]]; then
    echo "The destination disc differs from the selected image. Check the disc and retry." >&2
    exit 1
fi
cmp "$binary" "$staging/openfayth/ffx-play"
step="Installing OpenFayth"
echo "[5/5] Installing the verified files"
if [[ ! -d "$game" ]]; then
    mv -n "$staging/openfayth" "$game"
    test ! -d "$staging/openfayth"
else
    if [[ -f "$staging/openfayth/game.iso" ]]; then
        mv -n "$staging/openfayth/game.iso" "$game/game.iso"
        test ! -e "$staging/openfayth/game.iso"
    fi
    mv -n "$staging/openfayth/ffx-play" "$game/ffx-play"
    test ! -e "$staging/openfayth/ffx-play"
fi
if [[ ! -e "$launcher" ]]; then
    cp portmaster/OpenFayth.sh "$staging/OpenFayth.sh"
    chmod +x "$staging/OpenFayth.sh"
    mv -n "$staging/OpenFayth.sh" "$launcher"
    test ! -e "$staging/OpenFayth.sh"
fi
echo "Ready. Refresh your games list and select Final Fantasy X under Ports."
