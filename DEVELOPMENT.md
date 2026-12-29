# Development log

## 2026-12-29

Cloned the empty mtoensing/ffx-portmaster repository locally. Reviewed
OpenFayth's README, development notes, architecture, build instructions,
Cargo workspaces, installer, launchers, CI and setup workflows. The six
open issues covered setup, Android, transition slowdowns and feature
requests. The 1.2.4 setup release supplies desktop installers. Its
handheld build is an ARM64 test without a disc.

Checked the live KNULLI installation, including the Sternenfuchs and
Stuntraser launchers. The SDL probe identified the controller and
completed ten swaps without errors. Audio initially failed with
`Host is down` over SSH. Matching EmulationStation's XDG_RUNTIME_DIR
opened the default ALSA device. No governor or firmware changes were made.

Checked the Mac, NAS PS2 collections and handheld. Both ISO candidates
failed the upstream PAL check with SLPS_250.88. The original files were
left in place. The local SHA-256 step runs after a successful disc check.

Built the unmodified ARM64 release stub in Docker, transferred it to
`/userdata/system/openfayth-test` and confirmed startup and the expected
missing-disc diagnostic. The real engine initialized on Mali, but the
postprocessing pass generated GL_INVALID_OPERATION on every presentation.

The wgpu-hal GLES backend selected COLOR_ATTACHMENT0 even when rendering
to the default framebuffer. The isolated patch includes DefaultRenderbuffer
in the existing external framebuffer branch, skipping the inappropriate
glDrawBuffers call. Rebuilt with Zig and Cortex-A53 flags. Repeated the
probe from a fresh checkout. Both patched runs completed with zero errors
and the correct pixel. The Zig stub resolved all shared libraries and
reached the disc check on the handheld.

Prepared the local PortMaster launcher, metadata, original generated
cover, licenses and private desktop scripts. The [packaging guide](https://portmaster.games/contribute/porting/packaging/)
requires a gameplay screenshot. Keep captures local and resolve the rights
to any submission assets before publishing. The initial development work was local.

## Additional disc checks and hardware measurements

Inspected the NAS directly over SSH, including the PS2 collection,
Syncthing and the recycle folder. Searched local storage and Dropbox
for the disc name and serial. The Steam Deck was unreachable. The two
CHDs use 2448-byte padded MODE1 sectors. Read the compressed maps and
first 8 MiB of logical data using chdman 0.276, then checked the boot
records with OpenFayth. The US image returned SLUS_203.12 and the
International image returned SLPS_250.88. Both are explicitly rejected
by the upstream converter. Added a preflight for these CHDs and tested
both rejections without modifying their source files.

Ran the PortMaster launcher in the test directory with the actual
OpenFayth interface shader and recorded a framebuffer capture. Tested
all five internal resolutions and measured the time spent swapping
buffers with intervals 1 and 0. Both gave approximately 30 swaps/s.
The result is specific to the disc-free test under SSH while
EmulationStation was running. See BENCHMARKS.md for raw measurements
and the scope of the conclusions.

## Preflight before the PAL disc arrives

Rechecked the device over SSH. Prepared the private test game directory,
verified the launcher and renderer hashes after transfer, and compiled
ps2-emit and gen-modules in the pinned ARM64 container. The test runner
now captures device telemetry, exit status, logs and timed screenshots.
The first preflight recorded a 640×480 framebuffer image, 300 UI swaps
at 30.06 swaps/s, zero GL errors and exit status 0. The sample transfer
of 7.1 MB ran at 10.2 MB/s. The full disc transfer may vary.

## PAL release build

The NAS import verified both extracted images by SHA-256 and moved them
to the PS2 collection. OpenFayth accepted the English PAL SCES_504.90
image, including its code hash. The International image is SLPS_250.88.
The private Mac copy and the NAS file matched. The upstream generator
translated 584 modules. The patched Cortex-A53 release build finished in
5m56s of Cargo compilation. The 63 MiB binary matched its local SHA-256
on the RG40XX-H and all linked libraries resolved. The highest glibc
symbol version was 2.28. Game assets and generated code stay in private
storage.

## First native game launches

After a 22m09s transfer, the RG40XX-H passed the ISO and binary SHA-256
checks. The test binary loaded the disc, opened SDL2 on Mali, initialized
native sound and displayed the project logo and opening credits. The SSH
launcher reached its 3000-VBlank limit and exited successfully.

The first input trial entered Load and found no card data. A second run
reached New Game and the Sphere Grid selection. EmulationStation's
screensaver intermittently overlaid the direct SSH test. Moved the
verified binary and ISO to /userdata/roms/ports/openfayth, installed
OpenFayth.sh, refreshed the game list and started the actual Ports entry
through the local EmulationStation interface.

The real launch detected the Anbernic RG40XX-H Controller. Scripted inputs
selected New Game and confirmed the Standard Sphere Grid. Verified the
campfire sequence on the display. The test ended at VBlank 6201 and
returned to EmulationStation. Captures are private under .work/.

## First playable scene and save tests

Extended the EmulationStation run to 15000 VBlanks. OpenFayth saved
snapshots at VBlanks 6001 and 10001, then returned to EmulationStation
after 303.7 s. On the next launch it loaded the latter successfully,
restored the sound and continued to Zanarkand. A second resume at VBlank
18501 allowed movement down the bridge with scripted directional inputs.
Tidus reached the fans and interacted with them. Test snapshots and pad
scripts were moved to /userdata/system/openfayth-test/states-check.
The normal launcher was restored and launched from Ports without a
time limit, scripted input or snapshot loading. No changes were made to
global KNULLI settings.

## Performance and package preparation

The Mali-G31 driver exposes GL_EXT_buffer_storage. OpenFayth has a
built-in switch that avoids wgpu's repeated buffer allocation in that
path. Tested it at 640×480 and compared with the native 512×416 mode.
The matched-temperature repeat confirmed a 20.4 to 24.8 FPS gain in
the second scene. Enabled the option specifically for RG40XX-H under
KNULLI. Verified the environment of the actual EmulationStation launch.

Built the PortMaster ZIP and separate desktop preparation archive using
explicit file lists. Checked the ZIPs, validated metadata, and tested
a private install into a fresh local card layout using the existing
build. The launcher and executable matched byte for byte, the ISO hash
matched, and a second install refused to overwrite the first. Corrected
the wgpu license references to the full MIT and Apache texts.
The private 640×480 gameplay capture is staged under .work/portmaster-preview.
It stays out of Git and the public package. No publication or PR was made.
