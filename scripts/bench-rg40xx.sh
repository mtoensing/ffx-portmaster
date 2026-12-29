#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
target="${RG40XX_USER:-root}@${RG40XX_HOST:-192.168.178.76}"
dir=/userdata/system/openfayth-test
ssh "$target" "test \"\$(cat /proc/device-tree/model | tr -d '\\000')\" = 'Anbernic RG40XX-H' && test -x $dir/engine-probe"
scp 'portmaster/OpenFayth.sh' "$target:$dir/launch.sh"
case "${1:-all}" in
    all) flags= ;;
    single) flags='export FFX_PROBE_SINGLE=1' ;;
    unsynced) flags='export FFX_PROBE_SINGLE=1 FFX_PROBE_UNSYNCED=1' ;;
    *) echo "Use all, single or unsynced" >&2; exit 2 ;;
esac
ssh "$target" "$flags
$(cat <<'REMOTE'
cd /userdata/system/openfayth-test || exit 1
export HOME=/userdata/system FFX_TEST_DIR=$PWD FFX_PROBE_UI=1
bash launch.sh &
launcher=$!
while kill -0 "$launcher" 2>/dev/null; do
    pid=$(pidof engine-probe)
    if [ -n "$pid" ]; then
        printf "%s " "$(date +%s)"
        cat /sys/class/thermal/thermal_zone0/temp /sys/class/misc/mali*/device/devfreq/*/cur_freq | tr "\n" " "
        awk "/^MemAvailable/ {print \$2}" /proc/meminfo
        grep -E "^(VmHWM|VmRSS):" /proc/$pid/status
        grep "^cpu[0-9]" /proc/stat
        grep 'Utilisation' /sys/kernel/debug/sunxi_gpu/dump
    fi
    sleep 1
done > samples.txt
wait "$launcher"
REMOTE
)" 2>&1 | tee .work/ui.log
scp "$target:$dir/samples.txt" .work/ui-samples.txt
scp "$target:$dir/probe.ppm" .work/probe.ppm
