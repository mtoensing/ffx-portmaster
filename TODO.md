# Remaining work

- [x] Verify the RG40XX-H, SDL, graphics context, controller mapping and audio device.
- [x] Reproduce the GLES default framebuffer error and verify the patch twice.
- [x] Test the Zig-linked ARM64 stub on KNULLI.
- [x] Check both ISO and CHD boot records and reject unsupported discs before building.
- [x] Run the test launcher, capture the UI test grid and measure frame pacing at five resolutions.
- [ ] Locate a supported PAL image, preferably German SCES_504.92, and record its local checksum.
- [ ] Generate the private release executable, deploy and capture the first launch.
- [ ] Verify disc loading, opening video, title, controller input, new game and first playable sequence.
- [ ] Verify exploration, battle, menus, audio synchronization, saving and loading.
- [ ] Test EmulationStation launch, KNULLI hotkey exit and Select + Start fallback.
- [ ] Collect the scene measurements in BENCHMARKS.md and identify the bottleneck.
- [ ] Compare one change at a time, including compiler settings, GPU passes and memory use where indicated.
- [ ] Verify sustained play for 30 minutes and document any visual errors.
- [ ] Complete package validation and review artwork rights before any submission.
