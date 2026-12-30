# OpenFayth on RG40XX-H

Local PortMaster project for running Final Fantasy X on KNULLI. The English
PAL build reached the first playable scene in Zanarkand on the RG40XX-H at
640×480. EmulationStation launch and snapshot restoration worked. A playable
build needs a European PS2 image. The Japanese International image failed
the upstream disc check.

## Test build

See the [tester instructions](TESTING.md) for the tested Mac build
and the separate OpenFayth 1.3.5 ARM64 engine. Both require a European
PS2 disc. The engine archive is for the newer split build only.

## Prepare a private build

Download [the pre-release](https://github.com/mtoensing/ffx-portmaster/releases)
and extract `openfayth-preparation.zip` on an Apple Silicon Mac. Start
Docker Desktop and double-click `OpenFayth Setup.command`. Choose your
own European PS2 ISO or CHD and the mounted `roms/ports` folder. The
assistant checks the disc, builds the ARM64 executable locally, copies
the files and verifies them. Refresh the games list and select Final Fantasy X.

The same setup works in Terminal with
`scripts/prepare.sh "/path/to/disc.iso" "/path/to/roms/ports"`.
The standalone `openfayth.zip` contains the launcher and metadata for
an existing PortMaster installation. See [BUILD.md](BUILD.md) for details.

Keep the ISO, generated Rust, game executable, saves and captures private.
The upstream [OpenFayth license](https://github.com/mugigi/OpenFayth#licence)
covers the open-source engine. The compatibility patch uses wgpu-hal's
MIT or Apache-2.0 terms.

[Hardware and compatibility](COMPATIBILITY.md) · [Measurements](BENCHMARKS.md)
· [PortMaster testing](PORTMASTER.md) · [Development log](DEVELOPMENT.md) · [Remaining work](TODO.md)
