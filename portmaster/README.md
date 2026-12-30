# Final Fantasy X

## Notes

Thanks to mugigi and the OpenFayth contributors for the native engine.
Use your own European PS2 disc image (SCES_504.90–94). The ARM64 executable
is generated locally from that disc. Keep both files private.

## Installation

Download `openfayth-preparation.zip` from the
[project releases](https://github.com/mtoensing/ffx-portmaster/releases).
On an Apple Silicon Mac, start Docker Desktop and open
`OpenFayth Setup.command`. Select the ISO or CHD from your own European
PS2 disc and the mounted `roms/ports` folder. The helper builds the game
locally and verifies both files. Refresh the games list and select Final Fantasy X.

Alternatively, use OpenFayth Setup on a PC with the Linux handheld target.
For 1.3.5, copy `ffx-play`, `libgame_code.so`, `game-code.txt` and your
`game.iso` to `ports/openfayth/`. See the [tester instructions](https://github.com/mtoensing/ffx-portmaster/blob/main/TESTING.md).
The tested RG40XX-H uses 640×480 with a 30 FPS target. On Mali-G31 the
launcher sets this on first run. Existing settings take precedence.

## Controls

Use the D-pad and analog sticks. In 1.2.4, press Select on the title
screen or while paused. In 1.3.5, hold Select to open settings.
Press Select + Start together to exit.
The port keeps settings, memory cards and save states inside its game folder.
The last launch log is `log.txt`.

The English PAL build has been tested on the RG40XX-H with KNULLI.
EmulationStation launch, the first playable sequence and snapshot
restoration worked with scripted input. Physical button input and
the standard KNULLI exit hotkey still need testing.

OpenFayth uses GPL-3.0-or-later. The wgpu-hal compatibility patch follows
the upstream MIT or Apache-2.0 terms. The cover is original AI-generated
artwork for this project. See the included licenses.
