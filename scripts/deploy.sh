#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
target="${RG40XX_USER:-root}@${RG40XX_HOST:-192.168.178.76}"
dir=/userdata/system/openfayth-test/game
binary=.work/OpenFayth/dist/handheld/ffx-play
[[ -x "$binary" && -f .work/disc.sha256 ]]
shasum -a 256 -c .work/disc.sha256
iso=$(cut -c67- .work/disc.sha256)
python3 .work/OpenFayth/tools/generate.py --check-iso "$iso"
ssh "$target" "set -e
    test \"\$(cat /proc/device-tree/model | tr -d '\\000')\" = 'Anbernic RG40XX-H'
    mkdir -p $dir
    cd $dir
    test ! -e game.iso
    test ! -e ffx-play
    df -h ."
if [[ "${FFX_STAGED_ISO:-0}" != 1 ]]; then
    rsync -t --partial --inplace --progress -- "$iso" "$target:$dir/game.iso.part"
fi
rsync -t --partial --inplace -- "$binary" "$target:$dir/ffx-play.part"
scp 'portmaster/OpenFayth.sh' "$target:$dir/launch.sh"
disc_hash=$(cut -c1-64 .work/disc.sha256)
bin_hash=$(shasum -a 256 "$binary" | cut -c1-64)
ssh "$target" "set -e
    cd $dir
    echo '$disc_hash  game.iso.part' | sha256sum -c -
    echo '$bin_hash  ffx-play.part' | sha256sum -c -
    chmod +x ffx-play.part
    ldd ./ffx-play.part > dependencies.txt
    cat dependencies.txt
    if grep -q 'not found' dependencies.txt; then exit 1; fi
    mv -n game.iso.part game.iso
    mv -n ffx-play.part ffx-play"
