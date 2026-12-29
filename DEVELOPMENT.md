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
to any submission assets before publishing. The repository remains local.
