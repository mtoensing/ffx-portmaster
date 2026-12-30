# Final Fantasy X on PortMaster

Use a fresh `roms/ports` folder for the first test. You need a 64-bit ARM
handheld, PortMaster and your own European PS2 disc image (SCES-50490
through SCES-50494). Keep the ISO, generated code and saves private.

## Apple Silicon Mac with Docker Desktop

Download **openfayth-preparation.zip** from the
[project releases](https://github.com/mtoensing/ffx-portmaster/releases).
Unzip it, start Docker Desktop and open **OpenFayth Setup.command**.
Choose your ISO or CHD and the mounted `roms/ports` folder. The assistant
builds the game locally and installs the launcher. Allow time for the
first build and the copy to the card.

This path uses the tested OpenFayth 1.2.4 source and GLES fix. To try
the optional faster recovery patch on a fresh installation, run
`FFX_FAST_RECOVERY=1 scripts/prepare.sh "/path/to/disc.iso" "/path/to/roms/ports"`.
See [measurements](BENCHMARKS.md#30-fps-recovery).

## Windows or Linux PC

Extract **openfayth.zip** into `roms/ports`. Use
[OpenFayth Setup 1.3.5](https://github.com/mugigi/OpenFayth/releases/tag/setup-v1.3.5)
with your European ISO and select **Linux handheld**. Copy the following
files into `roms/ports/openfayth/` from the generated game folder.

- `ffx-play`
- `libgame_code.so`
- `game-code.txt`
- `game.iso`

The separate **engine-handheld.tar.gz** is the official ARM64 engine
from OpenFayth 1.3.5, interface 1. It is included for testers who already
have the matching private library. It contains only `ffx-play` and
`engine.txt`. A fresh Setup run supplies the engine automatically.
Keep the 1.2.4 and 1.3.5 installations separate.

The upstream [source and build instructions](https://github.com/mugigi/OpenFayth/tree/b8d544b8605458ee1d3952013a83a6a511fcadf4)
cover this engine under GPL-3.0-or-later. The archive SHA-256 is
`d5109374e239421a99586ef8ee6d2d8181e5cd6d06bc3bbe1e0e6b36761ca194`.

## On the handheld

Refresh the games list and choose **Final Fantasy X** under Ports.
Press **Select + Start** together to quit. In 1.2.4 use **Select** at
the title screen or while paused to open settings. In 1.3.5 hold
**Select**. On the RG40XX-H the launcher chooses 30 FPS on first run.

Please report the device, firmware, OpenFayth version, resolution and
disc language. Try movement, a battle, sound, saving, loading and exit.
Include the first error from `openfayth/log.txt` if something fails.

The 1.2.4 build ran on the RG40XX-H with KNULLI at 640×480. The 1.3.5
engine is a separate upstream option awaiting a handheld test here.
