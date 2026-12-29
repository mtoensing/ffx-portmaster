# OpenFayth on RG40XX-H

Local PortMaster project for running Final Fantasy X on KNULLI. The English
PAL build reached the first playable scene in Zanarkand on the RG40XX-H at
640×480. EmulationStation launch and snapshot restoration worked. A playable
build needs a European PS2 image. The Japanese International image failed
the upstream disc check.

## Prepare a private build

On an Apple Silicon Mac with Docker running, Git and Python 3.9 or later:

```sh
scripts/build.sh "/path/to/European Final Fantasy X.iso"
scripts/deploy.sh
scripts/run-test.sh
```

The build also accepts a supported CHD. The test uses the RG40XX-H at
`root@192.168.178.76` by default. Override
`RG40XX_HOST` and `RG40XX_USER` as needed. The launcher writes to
`/userdata/system/openfayth-test/game` and stops after 3,000 game VBlanks
by default. Use [BUILD.md](BUILD.md) for a manual installation.

Keep the ISO, generated Rust, game executable, saves and captures private.
The upstream [OpenFayth license](https://github.com/mugigi/OpenFayth#licence)
covers the open-source engine. The compatibility patch uses wgpu-hal's
MIT or Apache-2.0 terms.

[Hardware and compatibility](COMPATIBILITY.md) · [Measurements](BENCHMARKS.md)
· [Development log](DEVELOPMENT.md) · [Remaining work](TODO.md)
