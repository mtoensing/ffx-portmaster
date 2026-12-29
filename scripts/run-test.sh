#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
target="${RG40XX_USER:-root}@${RG40XX_HOST:-192.168.178.76}"
dir=/userdata/system/openfayth-test/game
ssh "$target" "cd $dir && test -x ffx-play && test -f game.iso && \
    HOME=/userdata/system XDG_RUNTIME_DIR=/var/run FFX_TEST_DIR=$dir \
    FFX_PLAY_MAX_VBL=${FFX_PLAY_MAX_VBL:-3000} bash launch.sh" 2>&1 | tee .work/game.log
