#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
commit=44ba65de87ecb5430b17d2adb468263e9a3a0b48
source_dir="$PWD/.work/OpenFayth"
image=rust:1.91-bookworm@sha256:c1e5f19e773b7878c3f7a805dd00a495e747acbdc76fb2337a4ebf0418896b33
if [[ $# != 1 ]]; then
    echo "Usage: scripts/build.sh /path/to/european.iso | /path/to/european.chd | --probe" >&2
    exit 2
fi
if [[ "$1" != --probe ]]; then
    iso="$(python3 -c 'import pathlib,sys; print(pathlib.Path(sys.argv[1]).resolve(strict=True))' "$1")"
fi
mkdir -p .work
if [[ ! -d "$source_dir/.git" ]]; then
    git clone https://github.com/mugigi/OpenFayth.git "$source_dir"
    git -C "$source_dir" checkout --detach "$commit"
fi
[[ $(git -C "$source_dir" rev-parse HEAD) == "$commit" ]]
for patch in "$PWD"/patches/{scene-pacing,fast-recovery}.patch; do
    if git -C "$source_dir" apply --reverse --check "$patch" 2>/dev/null; then
        git -C "$source_dir" apply --reverse "$patch"
    fi
done
git -C "$source_dir" diff --exit-code HEAD -- . ':(exclude)game/Cargo.lock'
if [[ "$1" != --probe ]]; then
    if [[ "$iso" == *.[cC][hH][dD] ]]; then
        if ! docker image inspect ffx-chd-check >/dev/null 2>&1; then
            mkdir -p .work/empty
            docker build -t ffx-chd-check -f - .work/empty <<'EOF'
FROM debian:trixie-slim
RUN apt-get update && apt-get install -y --no-install-recommends mame-tools
EOF
        fi
        iso=$(python3 scripts/check-chd.py "$iso")
    fi
    echo "Checking the PAL disc and calculating its checksum."
    python3 "$source_dir/tools/generate.py" --check-iso "$iso"
    shasum -a 256 "$iso" > .work/disc.sha256.pending
fi
zig=zig-linux-aarch64-0.13.0
if [[ ! -f .work/zig.tar.xz ]]; then
    curl -fsSL --retry 3 "https://ziglang.org/download/0.13.0/$zig.tar.xz" -o .work/zig.tar.xz.part
    mv .work/zig.tar.xz.part .work/zig.tar.xz
fi
echo "041ac42323837eb5624068acd8b00cd5777dac4cf91179e8dad7a7e90dd0c556  .work/zig.tar.xz" | shasum -a 256 -c -
[[ -x .work/$zig/zig ]] || tar -xf .work/zig.tar.xz -C .work
container=(docker run --rm --platform linux/arm64 --cpus=2 -v "$source_dir:/src"
    -v "$PWD/.work:/work" -e CARGO_HOME=/work/cargo -e ZIG="/work/$zig/zig"
    -e CARGO_BUILD_JOBS=2 -w /src)
if [[ ! -d .work/wgpu-hal-24.0.4 ]]; then
    if [[ ! -d "$source_dir/game/generated" ]]; then
        "${container[@]}" "$image" python3 tools/generate.py --stub
    fi
    "${container[@]}" "$image" cargo fetch --manifest-path game/Cargo.toml --target aarch64-unknown-linux-gnu
fi
echo "Applying the OpenGL ES compatibility patch."
bash scripts/patch-gles.sh
if [[ "$1" == --probe ]]; then
    "${container[@]}" "$image" python3 tools/generate.py --stub
    "${container[@]}" -e CARGO_TARGET_AARCH64_UNKNOWN_LINUX_GNU_LINKER=/src/scripts/handheld/zig-cc \
        -e CC_aarch64_unknown_linux_gnu=/src/scripts/handheld/zig-cc \
        -e 'CARGO_TARGET_AARCH64_UNKNOWN_LINUX_GNU_RUSTFLAGS=-C target-cpu=cortex-a53' \
        "$image" cargo build --release --manifest-path game/Cargo.toml --target aarch64-unknown-linux-gnu --bin ffx-play
    exit 0
fi
echo "Translating the disc and compiling the ARM64 executable."
applied=()
restore_sources() {
    for patch in "${applied[@]}"; do
        git -C "$source_dir" apply --reverse "$patch"
    done
}
if [[ "${FFX_SCENE_PACING:-0}" == 1 ]]; then
    echo "Enabling experimental pacing for scenes without interpolation."
    applied+=("$PWD/patches/scene-pacing.patch")
fi
if [[ "${FFX_FAST_RECOVERY:-0}" == 1 ]]; then
    echo "Enabling faster recovery after brief 30 FPS drops."
    applied+=("$PWD/patches/fast-recovery.patch")
fi
if [[ ${#applied[@]} -gt 0 ]]; then
    git -C "$source_dir" apply "${applied[@]}"
    trap restore_sources EXIT
fi
# Keep Rust's memory-mapped build products on the container filesystem.
# Reusing a macOS bind-mounted target directory can trigger SIGBUS in rustc.
"${container[@]}" -e CARGO_TARGET_DIR=/tmp/ffx-target -v "$iso:/disc.iso:ro" "$image" \
    python3 scripts/install.py --target handheld -j2 --iso /disc.iso 2>&1 | tee .work/build.log
shasum -a 256 -c .work/disc.sha256.pending
mv .work/disc.sha256.pending .work/disc.sha256
echo "${FFX_SCENE_PACING:-0}" > .work/scene-pacing
echo "${FFX_FAST_RECOVERY:-0}" > .work/fast-recovery
shasum -a 256 .work/disc.sha256 .work/scene-pacing .work/fast-recovery "$source_dir/dist/handheld/ffx-play" \
    scripts/build.sh scripts/patch-gles.sh patches/*.patch > .work/build.sha256
