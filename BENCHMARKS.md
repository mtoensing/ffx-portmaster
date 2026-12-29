# RG40XX-H measurements

## 2026-12-29 · GLES compatibility

The hardware probe creates a real SDL ES context and uses OpenFayth's
wgpu engine, scene target, postprocessing shader and default framebuffer.
The workload is 120 clear-and-present cycles at 640×480. The scene
color changes each frame. Timing includes initial pipeline work and
synchronous GL debug output. EmulationStation was running in the background.

| Build | Swaps | Elapsed | GL errors | Final RGB |
| --- | ---: | ---: | ---: | --- |
| Stock wgpu-hal 24.0.4 | 120 | 3.940 s | 120 | Unchecked |
| Patched, Cortex-A53 | 120 | 3.854 s | 0 | 20, 119, 80 |
| Fresh checkout, patched | 120 | 3.984 s | 0 | 20, 119, 80 |

The corrected output matches the expected pixel. The stock run logged
`glDrawBuffers::the default framebuffer does not have numbered color attachments`.
The difference in build flags and debug output prevents a speed comparison.
These are graphics checks. Gameplay FPS, PAL simulation speed and frame
pacing remain unmeasured.

## PortMaster launcher and UI benchmark

The test launcher ran a disc-free workload of 64 animated interface quads
through OpenFayth's own UI shader and postprocessing pass. The physical
display stayed at 640×480. Each row covers 30 warm-up frames followed by
300 timed frames. The 1% low uses the mean duration of the three slowest
frames. [Device framebuffer capture](.work/probe.png) shows the test grid.

| Internal size | Swaps/s | Mean ms | p99 ms | 1% low | GL errors |
| --- | ---: | ---: | ---: | ---: | ---: |
| 640×480 | 29.96 | 33.38 | 34.40 | 28.40 | 0 |
| 512×384 | 30.01 | 33.32 | 34.15 | 29.14 | 0 |
| 480×360 | 30.21 | 33.10 | 34.08 | 29.10 | 0 |
| 400×300 | 30.31 | 32.99 | 34.34 | 28.98 | 0 |
| 320×240 | 29.86 | 33.49 | 34.27 | 29.05 | 0 |

The process peaked at 63124 KiB RSS. Available RAM stayed above 713876 KiB.
System-wide CPU utilization by core was 21.4%, 23.4%, 23.4% and 26.8%.
Temperature ranged from 44.8 to 47.4 °C. The GPU clock stayed at 240 MHz.

At 640×480, a second run with swap interval 1 averaged 29.96 swaps/s and
30.71 ms inside SDL_GL_SwapWindow. Interval 0 gave 29.91 swaps/s and
30.82 ms in the same call. SDL accepted both settings. The driver reported
18–37% GPU utilization with interval 1. The time spent presenting dominates
this workload. EmulationStation was still active during SSH tests, so
repeat from an actual Ports launch before attributing the limit to KNULLI.
Keep the 640×480 baseline and upstream swap interval for the first game run.

## Gameplay protocol

Capture a fresh log per run. Hold the build, save, scene, settings and
firmware constant. Record the first and last VBlank for each scene. Use
three 30-second samples when the scene permits. For a shorter sequence,
measure the same complete segment. The log reports displayed FPS and
PAL speed separately. 100% corresponds to 50 VBlanks per second.

```sh
python3 scripts/benchmark.py .work/game.log title 500 2000
```

The VBlank numbers above illustrate the command. Use the actual scene
boundaries. Repeat for the opening, film playback, exploration, first
battle, menus and a demanding 3D scene. Record loading times and audio
behavior. Sample /proc/stat, /proc/meminfo, process VmHWM and thermal data
alongside the log. GPU utilization may be unavailable on this driver.
Per-frame timestamps are needed for 1% lows. The upstream one-second
samples give mean FPS and sampled memory only.

Start at 640×480. Upstream offers a native 512×416 mode, then 640×480
and larger targets. The requested 512×384, 480×360, 400×300 and 320×240
settings require changes to the resolution list. Test them only if the
baseline needs improvement. Preserve 4:3 and compare speed and frame
pacing before choosing the highest sustainable resolution.
