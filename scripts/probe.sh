#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
target="${RG40XX_USER:-root}@${RG40XX_HOST:-192.168.178.76}"
dir=/userdata/system/openfayth-test
source_dir="$PWD/.work/OpenFayth"
image=rust:1.91-bookworm@sha256:c1e5f19e773b7878c3f7a805dd00a495e747acbdc76fb2337a4ebf0418896b33
docker run --rm -v "$PWD:/src" -w /src stuntraser-dev:22.04 bash -ec '
    cc -DOPENFAYTH -fno-stack-protector -O2 -Wall -c scripts/probe.c -o .work/probe.o
    cp -L /usr/lib/aarch64-linux-gnu/{libSDL2-2.0.so.0,libEGL.so.1,libGLESv2.so.2} .work/
'
docker run --rm --cpus=2 -v "$source_dir:/src:ro" -v "$PWD:/project" -w /project "$image" bash -ec '
    deps=/src/game/target/aarch64-unknown-linux-gnu/release/deps
    engine=$(find "$deps" -name "libffx_engine-*.rlib" -print -quit)
    wgpu=$(find "$deps" -name "libwgpu-*.rlib" -print -quit)
    rustc --target aarch64-unknown-linux-gnu --edition 2021 -C target-cpu=cortex-a53 \
        -C opt-level=2 -C lto=thin -C codegen-units=1 -C link-arg=-Wl,--allow-shlib-undefined \
        -L dependency="$deps" -L dependency=/src/game/target/release/deps \
        --extern ffx_engine="$engine" --extern wgpu="$wgpu" \
        -C link-arg=.work/probe.o -C link-arg=.work/libSDL2-2.0.so.0 \
        -C link-arg=.work/libGLESv2.so.2 -C link-arg=.work/libEGL.so.1 \
        scripts/engine-probe.rs -o .work/engine-probe
'
ssh "$target" "test \"\$(cat /proc/device-tree/model | tr -d '\\000')\" = 'Anbernic RG40XX-H' && mkdir -p $dir"
scp .work/engine-probe "$target:$dir/"
ssh "$target" "cd $dir && XDG_RUNTIME_DIR=/var/run SDL_GAMECONTROLLERCONFIG_FILE=/userdata/system/.local/share/PortMaster/knulli/gamecontrollerdb.txt ./engine-probe" 2>&1 | tee .work/engine.log
