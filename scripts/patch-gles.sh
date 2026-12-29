#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
cargo="$PWD/.work/cargo"
source=("$cargo"/registry/src/*/wgpu-hal-24.0.4)
[[ -d "${source[0]}" ]]
target="$PWD/.work/wgpu-hal-24.0.4"
if [[ ! -d "$target" ]]; then
    staging=$(mktemp -d .work/patch.XXXXXX)
    cp -R "${source[0]}/." "$staging"
    sed -i.bak 's/\r$//' "$staging/src/gles/command.rs"
    patch -d "$staging" -p1 < patches/wgpu-hal-24.0.4.patch
    mv "$staging" "$target"
fi
printf 'paths = ["/work/wgpu-hal-24.0.4"]\n' > "$cargo/config.toml"
