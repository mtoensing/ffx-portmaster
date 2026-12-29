#!/usr/bin/env bash
# Package the preparation tools only. The build obtains the pinned engine sources at run time.
set -euo pipefail
cd "$(dirname "$0")/.."
mkdir -p dist
archive=dist/openfayth-preparation.zip
files=(README.md BUILD.md COMPATIBILITY.md DEVELOPMENT.md BENCHMARKS.md TODO.md
    scripts/build.sh scripts/check-chd.py scripts/prepare.sh scripts/patch-gles.sh
    scripts/deploy.sh scripts/run-test.sh scripts/benchmark.py scripts/benchmark-device.sh
    scripts/probe.sh scripts/probe.c scripts/engine-probe.rs patches/wgpu-hal-24.0.4.patch
    portmaster/OpenFayth.sh portmaster/README.md portmaster/cover.png
    portmaster/gameinfo.xml portmaster/port.json portmaster/openfayth/licenses/*)
staging=$(mktemp -d .work/desktop-package.XXXXXXXX)
zip -q "$staging/prepare.zip" "${files[@]}"
unzip -tq "$staging/prepare.zip"
mv "$staging/prepare.zip" "$archive"
rmdir "$staging"
echo "$archive"
