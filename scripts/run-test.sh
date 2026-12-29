#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
target="${RG40XX_USER:-root}@${RG40XX_HOST:-192.168.178.76}"
dir=/userdata/system/openfayth-test/game
limit=${FFX_PLAY_MAX_VBL:-3000}
[[ "$limit" =~ ^[0-9]+$ ]] || exit 2
case "${1:-game}" in
    game) binary=ffx-play ;;
    --probe) binary=engine-probe ;;
    *) echo "Usage: scripts/run-test.sh [--probe]" >&2; exit 2 ;;
esac
run="$binary-$(date -u +%Y%m%dT%H%M%SZ)"
local_dir=".work/runs/$run"
mkdir -p "$local_dir"
ssh "$target" "cd $dir && bash -s -- $binary $limit $run" <<'REMOTE' 2>&1 | tee "$local_dir/launch.log"
set -eu
binary=$1
export FFX_PLAY_MAX_VBL=$2
run=$3
test -x "$binary"
if [ "$binary" = engine-probe ]; then
    export FFX_PROBE_UI=1 FFX_PROBE_SINGLE=1
else
    test -f game.iso
fi
mkdir "$run"
export HOME=/userdata/system XDG_RUNTIME_DIR=/var/run FFX_TEST_DIR=$PWD
export FFX_AUDIO_STATS=1
if [ "$binary" = ffx-play ] && [ -f pad-test.txt ]; then
    export FFX_PAD_SCRIPT="$PWD/pad-test.txt"
fi
bash launch.sh &
launcher=$!
sample=0
while kill -0 "$launcher" 2>/dev/null; do
    pid=$(pidof "$binary" || true)
    if [ -n "$pid" ] && [ -f "/proc/$pid/status" ]; then
        printf 'time=%s ' "$(date +%s)"
        printf 'temperature_mC=%s ' "$(cat /sys/class/thermal/thermal_zone0/temp)"
        printf 'gpu_hz=%s\n' "$(cat /sys/class/misc/mali*/device/devfreq/*/cur_freq)"
        grep -E '^(VmHWM|VmRSS):' "/proc/$pid/status" || true
        grep '^MemAvailable' /proc/meminfo
        grep '^cpu[0-9]' /proc/stat
        grep 'Utilisation' /sys/kernel/debug/sunxi_gpu/dump || true
        if [ "$sample" = 3 ] || [ "$sample" = 15 ] || [ "$sample" = 45 ]; then
            knulli-screenshot "$PWD/$run/screen-$sample.png" || echo "Capture failed at $sample s"
        fi
        sample=$((sample + 1))
    fi
    sleep 1
done > "$run/samples.txt"
status=0
wait "$launcher" || status=$?
echo "Exit status: $status"
cp log.txt "$run/log.txt"
printf '%s\n' "$status" > "$run/status"
REMOTE
rsync -rt "$target:$dir/$run/" "$local_dir/"
if [[ "$binary" = ffx-play ]]; then
    cp "$local_dir/log.txt" .work/game.log
fi
echo "Local test records: $local_dir"
exit "$(cat "$local_dir/status")"
