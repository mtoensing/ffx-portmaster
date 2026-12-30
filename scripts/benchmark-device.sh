#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
target="${RG40XX_USER:-root}@${RG40XX_HOST:-192.168.178.76}"
port=/userdata/roms/ports
testing=/userdata/system/openfayth-test/states-check
name=${1:-baseline}
snapshot=${2:-6000}
case "$snapshot" in
    0|6000|10000|16500|18500|20500) ;;
    *) echo "Use 0 for a fresh start or a recorded test snapshot" >&2; exit 2 ;;
esac
case "$name" in
    baseline) extra='unset FFX_GL_WITHOUT_STORAGE' ;;
    no-storage) extra='export FFX_GL_WITHOUT_STORAGE=1' ;;
    native) extra='unset FFX_GL_WITHOUT_STORAGE; export FFX_NATIVE_SCALE=1' ;;
    native-no-storage) extra='export FFX_NATIVE_SCALE=1 FFX_GL_WITHOUT_STORAGE=1' ;;
    smooth30|smooth30-pacing|smooth30-recovery|smooth30-play) extra='export FFX_GL_WITHOUT_STORAGE=1' ;;
    smooth30-native) extra='export FFX_GL_WITHOUT_STORAGE=1 FFX_NATIVE_SCALE=1' ;;
    smooth30-no-skip) extra='export FFX_GL_WITHOUT_STORAGE=1 FFX_ENGINE_SKIP=0' ;;
    smooth30-audio-clock) extra='export FFX_GL_WITHOUT_STORAGE=1 FFX_AUDIO_BUFFER=1 FFX_AUDIO_CLOCK=1' ;;
    smooth30-audio-direct) extra='export FFX_GL_WITHOUT_STORAGE=1 FFX_AUDIO_BUFFER=1 FFX_AUDIO_CLOCK=0' ;;
    *) echo "Use baseline, no-storage, native, native-no-storage, smooth30, smooth30-play, smooth30-pacing, smooth30-native, smooth30-recovery, smooth30-no-skip, smooth30-audio-clock or smooth30-audio-direct" >&2; exit 2 ;;
esac
if [[ "$name" == smooth30-play && "$snapshot" != 18500 ]]; then exit 2; fi
if [[ "$name" == smooth30* && "$snapshot" == 18500 && "$name" != smooth30 ]]; then
    extra="$extra FFX_PAD_SCRIPT=$testing/pad-test.txt"
fi
run="$name-$snapshot-$(date -u +%Y%m%dT%H%M%SZ)"
duration=${FFX_BENCH_VBL:-3000}
[[ "$duration" =~ ^[1-9][0-9]*$ && "$duration" -ge 500 ]] || exit 2
load_snapshot=
if [[ "$snapshot" != 0 ]]; then
    load_snapshot="FFX_SNAPSHOT_LOAD=$testing/snap_play_$snapshot.bin"
fi
local_dir=".work/runs/$run"
mkdir -p "$local_dir"
base_hash=$(shasum -a 256 portmaster/OpenFayth.sh | cut -c1-64)
ssh "$target" "set -e
    cd $port
    test -z \"\$(pidof ffx-play || true)\"
    test $snapshot = 0 || test -f $testing/snap_play_$snapshot.bin
    if [[ '$extra' == *FFX_PAD_SCRIPT* ]]; then test -f $testing/pad-test.txt; fi
    echo '$base_hash  OpenFayth.sh' | sha256sum -c -
    mkdir $testing/$run"
rate=0
if [[ "$name" == smooth30* ]]; then rate=30; fi
ssh "$target" "printf 'frame_rate=$rate\n' > $testing/$run/settings.txt"
if [[ "$name" == smooth30-pacing || "$name" == smooth30-recovery ]]; then
    candidate=${FFX_BENCH_BINARY:-.work/OpenFayth/dist/handheld/ffx-play}
    feature=scene-pacing
    if [[ "$name" == smooth30-recovery ]]; then feature=fast-recovery; fi
    if [[ -z "${FFX_BENCH_BINARY:-}" && "$(cat ".work/$feature")" != 1 ]]; then
        echo "Build with $feature enabled or set FFX_BENCH_BINARY." >&2
        exit 1
    fi
    scp "$candidate" "$target:$testing/$run/ffx-play"
    extra="$extra; binary=../../../system/openfayth-test/states-check/$run/ffx-play"
fi
awk -v setup="export FFX_PLAY_MAX_VBL=$duration $load_snapshot FFX_DATA_DIR=$testing/$run FFX_AUDIO_STATS=1 FFX_MC_DIR=$testing/$run/memcard0" \
    -v extra="$extra" '
    /^get_controls$/ { print setup }
    /^pm_platform_helper / { print extra }
    /^export HOME=/ { sub(/ FFX_MC_DIR=.*/, "") }
    { print }
' portmaster/OpenFayth.sh > "$local_dir/launch.sh"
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
rsync -rt --exclude=ffx-play "$target:$testing/$run/" "$local_dir/"
python3 scripts/benchmark.py "$local_dir/log.txt" "$name" "$((snapshot + 250))" "$((snapshot + duration - 10))"
echo "$local_dir"
