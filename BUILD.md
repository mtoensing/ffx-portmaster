# Desktop preparation

The build uses OpenFayth commit `44ba65de87ecb5430b17d2adb468263e9a3a0b48`,
Rust 1.91 in a pinned ARM64 Linux image and Zig 0.13.0. Docker runs with
two CPUs. Allow space for the source, compiler cache and generated Rust.
Use an absolute disc path readable by Docker. For a NAS image outside
Docker's shared folders, copy the image to a local folder first.

The same build command accepts a v5 CHD. The checker reads the compressed
map and enough sectors to identify the disc before any full extraction.
Supported images are expanded privately under `.work/` with MAME chdman.
Allow 16 GiB free for conversion. Both the original and the converted image
remain local. Use the converted ISO directly for later builds.

`scripts/build.sh /path/to/disc.iso` checks the disc with upstream
`tools/generate.py --check-iso`, saves its SHA-256 under `.work/`, verifies
Zig, and invokes `scripts/install.py --target handheld -j2` with the ISO
mounted read-only. This generates the game's Rust functions, translates
the modules, builds the dispatch table and links the release executable
for Cortex-A53 and glibc 2.28. The script rechecks the disc checksum.
The build log is `.work/build.log`. Rust compiles inside Docker's Linux
filesystem to avoid errors reading cached compiler files on macOS shares.
The verified executable and the downloaded dependencies are cached locally.

The one-line [GLES patch](patches/wgpu-hal-24.0.4.patch) is applied to an
isolated copy of wgpu-hal via the local Cargo configuration. The engine
checkout uses upstream sources. When updating, change the commit pin,
start with a fresh private work directory, review the new wgpu-hal
version and repeat the hardware test before preparing the game.

## Disc-free checks

```sh
scripts/build.sh --probe
scripts/probe.sh
scripts/bench-rg40xx.sh
```

Run these before generating the game. The stub uses empty game crates.
The probe links the actual engine and uses the existing ARM64
`stuntraser-dev:22.04` Docker image for SDL2, EGL and GLES headers and
link libraries. The handheld supplies its own runtime libraries.
It briefly takes over the display and reports the final pixel and GL errors.
The benchmark runs the PortMaster launcher in the test directory and
captures a synthetic UI grid, per-frame statistics and system samples.
Use `single` or `unsynced` for the two 640×480 swap interval checks.
The logs and capture are in `.work/ui.log`, `.work/ui-samples.txt` and
`.work/probe.ppm`. Each run replaces those files.

The test runner stores each run separately under `.work/runs/`. It records
the exit status, launcher log, system samples and KNULLI screenshots at
roughly 3, 15 and 45 seconds when the process is still running. With the
engine probe installed in the test game directory, use
`scripts/run-test.sh --probe` to verify the recording path without a disc.
Use `scripts/run-test.sh` for the locally built game.

## Installation

On Apple Silicon, start Docker Desktop and open `OpenFayth Setup.command`
from the extracted preparation archive. Choose the European disc image and
the mounted `roms/ports` folder. You can also use a mounted network share.
The command-line equivalent is `scripts/prepare.sh /path/to/disc.iso /path/to/roms/ports`.

The helper checks the destination, builds locally, copies the files,
verifies the ISO and executable and installs the launcher. It can fill
an existing PortMaster shell and reuse an identical disc on the card.
A complete install is protected. For an unchanged ISO and build scripts
the helper checks the local SHA-256 manifest and reuses the build.
Use `scripts/build.sh` to force a rebuild. The first run needs Git,
Python 3.9 or later, Docker and an internet connection to fetch tools.
The RG40XX-H has about 1 GiB RAM and the tested KNULLI installation
lacks a compiler. The build runs on the Mac.

For the optional timing experiment, use
`FFX_SCENE_PACING=1 scripts/prepare.sh /path/to/disc.iso /path/to/roms/ports`
with a fresh destination. The patch checks for incoming game frames
more frequently in scenes where interpolation is disabled. See the
[comparison](BENCHMARKS.md#experimental-timing-for-scenes-without-interpolation).

For the separate 30 FPS recovery experiment, use
`FFX_FAST_RECOVERY=1 scripts/prepare.sh /path/to/disc.iso /path/to/roms/ports`.
This retries interpolation after two seconds when a brief load spike
causes skipped images. Sustained slowdowns still use the original delay.
The [measurements](BENCHMARKS.md#30-fps-recovery) cover both variants
independently. The build cache checks both flags.

Run `python3 scripts/package.py` for the local PortMaster ZIP and
`scripts/package-desktop.sh` for the desktop preparation archive.
Both use explicit lists of source files. A submission requires a cleared
640×480 image at `portmaster/screenshot.png`. Keep game captures private
unless distribution rights have been confirmed.

The test deployment checks the target model and refuses to replace an
existing ISO or executable. It verifies both transfers with SHA-256.
For manual installation, place `portmaster/OpenFayth.sh` in
`/userdata/roms/ports/`. In a new `openfayth/` folder beside it put:

- `.work/OpenFayth/dist/handheld/ffx-play` with execute permission
- Your checked ISO renamed to `game.iso`
- The local cover and license files from `portmaster/`

Refresh the EmulationStation games list and select Final Fantasy X under Ports.
Save files are local to the game directory in `memcard0/` and `states/`.
Use Select + Start for two seconds to exit. The KNULLI exit hotkey still
needs testing. Existing `settings.txt` values take precedence over defaults.
