#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
target="${RG40XX_USER:-root}@${RG40XX_HOST:-192.168.178.76}"
port=/userdata/roms/ports
testing=/userdata/system/openfayth-test/states-check
name=${1:-baseline}
snapshot=${2:-6000}
case "$snapshot" in
    6000|10000|18500|20500) ;;
    *) echo "Use a recorded test snapshot" >&2; exit 2 ;;
esac
case "$name" in
    baseline) extra='unset FFX_GL_WITHOUT_STORAGE' ;;
    no-storage) extra='export FFX_GL_WITHOUT_STORAGE=1' ;;
    native) extra='unset FFX_GL_WITHOUT_STORAGE; export FFX_NATIVE_SCALE=1' ;;
    native-no-storage) extra='export FFX_NATIVE_SCALE=1 FFX_GL_WITHOUT_STORAGE=1' ;;
    smooth30) extra='export FFX_GL_WITHOUT_STORAGE=1' ;;
    smooth30-play)
        [[ "$snapshot" == 18500 ]] || exit 2
        extra="export FFX_GL_WITHOUT_STORAGE=1 FFX_PAD_SCRIPT=$testing/pad-test.txt"
        ;;
    *) echo "Use baseline, no-storage, native, native-no-storage, smooth30 or smooth30-play" >&2; exit 2 ;;
esac
run="$name-$snapshot-$(date -u +%Y%m%dT%H%M%SZ)"
local_dir=".work/runs/$run"
mkdir -p "$local_dir"
base_hash=$(shasum -a 256 portmaster/OpenFayth.sh | cut -c1-64)
ssh "$target" "set -e
    cd $port
    test -z \"\$(pidof ffx-play || true)\"
    test -f $testing/snap_play_$snapshot.bin
    echo '$base_hash  OpenFayth.sh' | sha256sum -c -
    mkdir $testing/$run"
if [[ "$name" == smooth30* ]]; then
    ssh "$target" "printf 'frame_rate=30\n' > $testing/$run/settings.txt"
fi
sed "/^pm_platform_helper/i\\
export FFX_PLAY_MAX_VBL=3000 FFX_SNAPSHOT_LOAD=$testing/snap_play_$snapshot.bin FFX_DATA_DIR=$testing/$run FFX_AUDIO_STATS=1 FFX_MC_DIR=$testing/$run/memcard0
" portmaster/OpenFayth.sh > "$local_dir/launch.sh"
if [[ -n "$extra" ]]; then
    sed -i.bak "/^pm_platform_helper/i\\
$extra
" "$local_dir/launch.sh"
fi
scp "$local_dir/launch.sh" "$target:$testing/$run/launch.sh"
ssh "$target" "cd $port && cp $testing/$run/launch.sh OpenFayth.sh"
trap 'scp portmaster/OpenFayth.sh "$target:$port/OpenFayth.sh"' EXIT
ssh "$target" "cd $port/openfayth && bash -s -- $testing/$run" <<'REMOTE'
set -eu
out=$1
curl -fsS -m 10 --data-binary '/userdata/roms/ports/OpenFayth.sh' http://127.0.0.1:1234/launch
for i in $(seq 1 30); do
    if pidof ffx-play >/dev/null; then break; fi
    sleep 1
done
pid=$(pidof ffx-play)
count=0
while kill -0 "$pid" 2>/dev/null; do
    printf '%s ' "$(date +%s)"
    cat /sys/class/thermal/thermal_zone0/temp /sys/class/devfreq/gpu/cur_freq | tr '\n' ' '
    awk '/^MemAvailable/ {print $2}' /proc/meminfo
    grep '^VmHWM:' /proc/"$pid"/status || true
    grep '^cpu[0-9]' /proc/stat
    grep 'Utilisation' /sys/kernel/debug/sunxi_gpu/dump || true
    if [ "$count" = 15 ]; then knulli-screenshot "$out/frame.png" || true; fi
    count=$((count+1))
    sleep 1
done > "$out/samples.txt"
cp log.txt "$out/log.txt"
grep -q 'PLAY latest stats' "$out/log.txt"
REMOTE
rsync -rt "$target:$testing/$run/" "$local_dir/"
python3 scripts/benchmark.py "$local_dir/log.txt" "$name" "$((snapshot + 250))" "$((snapshot + 2990))"
echo "$local_dir"
