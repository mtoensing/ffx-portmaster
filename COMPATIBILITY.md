# Hardware and upstream compatibility

| Property | RG40XX-H observation |
| --- | --- |
| Firmware | KNULLI SCARAB_H, 20260511, Batocera 42, Linux 4.9.170 |
| CPU | AArch64, four Cortex-A53 cores, FP/ASIMD, AES, PMULL, SHA1/2, CRC32 |
| Clocks | schedutil, 480–1704 MHz. Mali simple_ondemand, 240–696 MHz |
| Memory | 996632 KiB total, 737628 KiB available at inspection, no swap |
| Storage | 315 GiB free under /userdata |
| Display | 640×480, 59.711 Hz |
| Graphics | Mali-G31 r0p0, one core reported by gpuinfo, EGL 1.4, GLES 3.2, Bifrost r20p0 |
| Libraries | glibc 2.40, SDL2 2.32.8, libEGL.so.1, libGLESv2.so.2 |
| Audio | SDL ALSA through PipeWire, 48 kHz stereo device opened with XDG_RUNTIME_DIR=/var/run |
| Controller | SDL ANBERNIC-keys, GUID 19000000010000000100000000010000, guide b11, back b9, start b10 |
| PortMaster | 2026.06.23-0015, /userdata/system/.local/share/PortMaster |

The device tree identifies the H616 family. The model string confirms
RG40XX-H and PortMaster reports H700. The driver exposes one GPU core
with available core mask 0x1. An MP2 configuration remains unverified.
Only this model was tested.

OpenFayth requests GLES 3.0 with 8-bit RGB and no window depth buffer.
The engine uses WebGL2 limits with one color attachment. Block compression
is optional. The driver reports 16 KiB uniform blocks, 8192-pixel textures,
four color attachments and GL_KHR_debug. Full extension lists are in
`.work/engine.log`. SDL handles input, audio and the GL surface. The FMV
decoder is Rust. The test binary resolved its glibc dependencies on KNULLI.

The [upstream README](https://github.com/mugigi/OpenFayth/blob/44ba65de87ecb5430b17d2adb468263e9a3a0b48/README.md)
reports normal speed on an unnamed ARM64 handheld. The
[1.2.4 release](https://github.com/mugigi/OpenFayth/releases/tag/setup-v1.2.4)
ships x86-64 setup programs. The release workflow tested an ARM64 stub.
The handheld launcher defaults to native 512×416 and temporarily changes
the governor. This project uses 640×480 and leaves schedutil active.
Default settings use 4:3, standard speed, original models, no interpolation,
HD textures, FSR or realistic shadows.

The main disc must be SCES_504.90–94. German is SCES_504.92.
Both local International ISOs identified as SLPS_250.88. The two CHDs
returned SLUS_203.12 and SLPS_250.88 from their actual SYSTEM.CNF records.
The English SCES_504.90 ISO passed the generator's code check and
the game booted on the RG40XX-H. The upstream translator and game
use the same disc at build time and runtime.

The initial game launch over SSH permitted the screensaver to draw over
the game. Use the EmulationStation Ports entry. The normal launcher uses
the built-in controller configuration supplied by KNULLI. The startup
log reports a 640×512 window request, while the actual output and engine
scene both measure 640×480. GL initialization completed and the normal
title and first playable area rendered on the physical display.
