# OpenFayth test request

**Final Fantasy X on ARM64** using [OpenFayth](https://github.com/mugigi/OpenFayth)
by mugigi and contributors. The player builds the executable from their
own European PS2 disc. Please keep the resulting game and saves private.

1. Extract the test package into `roms/ports`.
2. Run `OpenFayth Setup.command` from the
   [preparation archive](https://github.com/mtoensing/ffx-portmaster/releases)
   on an Apple Silicon Mac with Docker Desktop running. Select your PAL
   ISO or CHD and the mounted `roms/ports` folder.
3. Refresh the games list. Start Final Fantasy X under Ports. Use the D-pad or
   analog sticks. Select opens settings on the title screen or while
   paused. Hold Select + Start to quit.

Please report your device, firmware, resolution and GPU driver. Check
the title, movement, dialogue, a battle, audio, saving and returning
to the frontend. Include the first error from `openfayth/log.txt` if needed.

## Test coverage

- [ ] AmberELEC
- [ ] dArkOS
- [ ] muOS
- [x] KNULLI on RG40XX-H, English PAL, scripted input
- [ ] ROCKNIX with Libmali
- [ ] ROCKNIX with Panfrost
- [ ] ROCKNIX with Adreno (optional)
- [x] 640×480
- [ ] 480×320 (optional)
- [ ] 720×720 (optional)
- [ ] Higher resolutions (optional)

## PR preparation

The [Multiverse guide](https://github.com/PortsMaster-MV/PortMaster-MV-New/blob/main/CONTRIBUTING.md)
describes the candidate repository. The crew decides placement. Confirm
eligibility for this static recompilation before submission. The
[pre-release](https://github.com/mtoensing/ffx-portmaster/releases)
contains the launcher and preparation tools. The game is translated
on the player's computer because the tested handheld has 1 GiB RAM
and lacks the build toolchain.

- [ ] Confirm the target repository and the source requirements with the crew.
- [x] Capture a real 640×480 gameplay frame and prepare a local test ZIP.
- [ ] Confirm permission to distribute the capture before sharing the ZIP.
- [ ] Check the launcher against the current PortMaster controls and
  validate the final metadata. Record any changes from this preview.
- [ ] Run `python3 tools/build_release.py --quick-build openfayth`
  with the final files, collect test results and add the testing thread URL.
- [ ] Review the AI-assisted launcher, GLES patch integration, desktop
  setup and packaging scripts. Disclose the assistance in the PR.

## Private preview

On macOS, use a real device capture and a local checkout of the official
Multiverse tools. The helper compresses the original frame to a JPEG
under 100,000 bytes and points the game entry at that screenshot.

```sh
scripts/portmaster-preview.sh /path/to/handheld.png /path/to/PortMaster-MV-New
```

The verified test ZIP stays under `.work/`. The Zanarkand capture from
the RG40XX-H was 640×480 and 98,726 bytes. This preview uses the
screenshot as its menu image and omits the optional cover.
