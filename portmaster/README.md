# OpenFayth (Final Fantasy X)

## Notes

Thanks to mugigi and the OpenFayth contributors for the native engine.
Use your own European PS2 disc image (SCES_504.90–94). The ARM64 executable
is generated locally from that disc. Keep both files private.

## Installation

On an Apple Silicon Mac, use Docker and the desktop scripts in the
[project repository](https://github.com/mtoensing/ffx-portmaster).
For a mounted card, run `scripts/prepare.sh /path/to/disc.iso /path/to/roms/ports`.
Alternatively, build the Linux handheld target with OpenFayth Setup.
Put `ffx-play` and `game.iso` in `ports/openfayth/` beside the installed
launcher. Refresh the games list and choose OpenFayth under Ports.

## Controls

Use the D-pad and analog sticks. Select opens settings on the title screen
or while paused. Hold Select + Start for two seconds to exit.
The port keeps settings, memory cards and save states inside its game folder.
The last launch log is `log.txt`.

The English PAL build has been tested on the RG40XX-H with KNULLI.
EmulationStation launch, the first playable sequence and snapshot
restoration worked with scripted input. Physical button input and
the standard KNULLI exit hotkey still need testing.

OpenFayth uses GPL-3.0-or-later. The wgpu-hal compatibility patch follows
the upstream MIT or Apache-2.0 terms. The cover is original AI-generated
artwork for this project. See the included licenses.
