# OpenFayth (Final Fantasy X)

Prepare the ARM64 executable on your desktop using your own European PS2 disc.
Copy `OpenFayth.sh` to `ports/` and put `ffx-play` and `game.iso` in
`ports/openfayth/`. Keep both files private. Choose OpenFayth under Ports.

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
