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

## PAL game on RG40XX-H

All runs used the English SCES_504.90 build on KNULLI with the patched
GLES path, 640×480, 4:3 and original models. In-game FPS counts presented
images. PAL speed is the simulation rate relative to 50 VBlanks/s.
The numbers are means of the upstream PERF samples in the stated windows.

| Launch | Scene | VBlank range | FPS | PAL speed | Peak sampled RAM |
| --- | --- | --- | ---: | ---: | ---: |
| SSH | Opening credits | 1500–2900 | 15.9 | 100.0% | 353 MB |
| SSH | Memory card menu | 1500–2000 | 30.1 | 100.0% | 230 MB |
| EmulationStation | Title | 1150–1450 | 24.9 | 100.2% | 219 MB |
| EmulationStation | New Game, opening scene | 3600–6200 | 23.4 | 100.0% | 409 MB |

The initial boot took roughly 40 ms per simulation tick for the first
200 VBlanks. After loading, simulation speed reached 100%. The 124.6 s
EmulationStation run reported four audio buffer starvation events and no
discarded blocks. The game used scripted pad input, with the physical
controller detected. No full audio sync or physical button test yet.

The SSH run allowed EmulationStation's screensaver to draw over the game.
The actual Ports launch eliminated that overlap. The two opening windows
show different content, so they cannot establish a performance gain.

## Extended test and gameplay

| Launch | Scene | VBlank range | FPS | PAL speed | Peak sampled RAM |
| --- | --- | ---: | ---: | ---: | ---: |
| EmulationStation | Campfire and opening dialogue | 3600–11000 | 23.3 | 99.3% | 437 MB |
| EmulationStation | Zanarkand arrival | 12200–15000 | 25.0 | 100.1% | 400 MB |
| Snapshot resume | Zanarkand bridge | 15500–23000 | 24.9 | 99.1% | 328 MB |
| Snapshot resume | Movement and fans | 18850–21590 | 27.8 | 98.6% | 311 MB |

The longest uninterrupted test lasted 303.7 s, reaching VBlank 15001.
The audio diagnostics reported eight buffer starvation events and no
discarded blocks. The last row includes a snapshot write at VBlank 20501,
with a momentary audio buffer drop. The mean speed is a mean of reported
samples, including the save. Screenshots, logs and snapshots are private.

## Mali-G31 buffer storage experiment

Replayed the same private snapshots on the RG40XX-H through
EmulationStation. Each run advanced 3000 VBlanks. The summary uses
VBlanks +250 to +2990, excluding the initial load. The only tuning
variable was `FFX_GL_WITHOUT_STORAGE=1`, which hides
`GL_EXT_buffer_storage` from wgpu. One run also compared native 512×416.
The engine reports rendered FPS in half-second samples. The skipped
column counts discarded pictures at the 1000-rendered-frame log marker.

| Snapshot | Size | GL buffer storage | FPS | PAL speed | CPU | Skipped |
| --- | --- | --- | ---: | ---: | ---: | ---: |
| 6000 | 640×480 | Default | 23.7 | 100.0% | 39.4% | 65 |
| 6000 | 640×480 | Disabled | 24.9 | 100.1% | 26.1% | 11 |
| 10000 | 640×480 | Default | 20.6 | 100.0% | 37.8% | 243 |
| 10000 | 640×480 | Disabled | 24.5 | 99.0% | 25.0% | 4 |
| 10000 | 512×416 | Disabled | 24.8 | 100.0% | 25.6% | 5 |
| 10000 | 640×480 | Default, repeat | 20.4 | 100.0% | 37.1% | 255 |
| 10000 | 640×480 | Disabled, repeat | 24.8 | 100.1% | 25.7% | 5 |

The first 10000 pair had different temperatures after the handheld was
restarted. The repeat pair overlapped at 45–51 °C and 46–52 °C. In the
repeat, the number of samples below 20 FPS fell from 59 of 106 to 1 of 106.
The mean increased by 21.6%. Engine time fell from 36.49 to 10.05 ms
per rendered frame. The first optimized 10000 run had a temporary audio
buffer dip and a slow sample. The repeat had one underrun in each variant.
Keep 640×480 with the Mali workaround on the RG40XX-H. The original PAL
cadence in these scenes is close to 25 displayed images/s at 50 VBlanks/s.

Reproduce with `scripts/benchmark-device.sh baseline 10000` and
`scripts/benchmark-device.sh no-storage 10000` on this device with its
test snapshots. Both launch the port and restore the normal launcher
after the run. The benchmark requires an idle handheld. Raw logs and
system samples are in `.work/runs/`.

## 30 FPS with OpenFayth interpolation

The same 640×480 PAL build with the Mali workaround was tested with
`frame_rate=30` in isolated settings. Each 3000-VBlank test used the
same +250 to +2990 measurement window as the buffer tests.

| Snapshot | Scene | Mean FPS | Samples at 29–31 FPS | PAL speed |
| --- | --- | ---: | ---: | ---: |
| 10000 | Opening transition | 29.9 | 101/106 | 100.0% |
| 18500 | Zanarkand bridge, stationary | 30.1 | 104/105 | 100.0% |
| 18500 | Walking to the fans and interacting | 30.1 | 101/105 | 100.0% |

The moving test included a brief 25 FPS, 95% sample during a transition.
The log reported a pause in interpolation outside 3D and subsequent
resumption. The engine's skipped counter rose from 2 to 252 between the
500 and 1000 frame marks, so the average alone does not establish smooth
pacing. All three tests recorded one audio starvation event apiece.
The current handheld installation uses `frame_rate=30` in its own
settings.txt. The launcher defaults to 30 FPS on Mali-G31 only when
there is no settings file.

## Experimental timing for scenes without interpolation

The same Zanarkand route at snapshot 18500 included a 2D segment.
The experimental patch lets the scheduler check for new game frames
at 60 Hz while interpolation is unavailable. The 3D target stays at 30.

| Build | Mean FPS | FPS range | PAL speed | Skipped at frame 1500 |
| --- | ---: | ---: | ---: | ---: |
| Standard | 30.1 | 25–32 | 100.0% | 252 |
| Standard, repeat | 30.1 | 27–31 | 100.0% | 251 |
| Experimental | 32.2 | 29–40 | 100.0% | 135 |

The 2D section reached 40 FPS. The change reduced the skipped count
by 46% against the repeat. Each run recorded one audio starvation event.
The experimental run also used the updated controller launcher.
These are engine counts, with no independent measurement of display
refresh or visual smoothness. The patch is optional pending further
tests in menus, battles and films.

## Repeatability and sustained playback

The regular RG40XX-H launcher ran through the unattended opening loop
for more than 43 minutes. The test covered the title and attract sequence.
It measures sustained playback, with scripted exploration measured separately.
Over VBL 12735–129273 the engine reported 28.9 FPS at 100.0% PAL speed
and a peak sampled 443 MB of RAM. Of 4,531 half-second samples, 3,459
were at 29–31 FPS and 985 were below 28. The worst sample (2 FPS)
included a map load. The first map in the repeated loop accounted for
956 of the 985 low samples. The log shows repeated transitions out of
interpolation and a recovery delay of roughly 8 or 16 seconds.

```sh
python3 scripts/benchmark.py .work/long-run.log intro 12735 129273
```

The next tests used isolated settings and the same 3,000-VBlank runs
as above. The intro includes two cross-fades. The Zanarkand route includes
a 2D passage. Counts below 28 FPS and below 98% PAL speed describe
individual samples, not individual frames.

| Scene | Variant | Mean FPS | 29–31 FPS | Below 28 FPS | Below 98% speed | Mean PAL speed |
| --- | --- | ---: | ---: | ---: | ---: | ---: |
| 6000 | 640×480 | 29.5 | 94/106 | 9 | 2 | 100.0% |
| 6000 | Scene pacing | 29.6 | 88/106 | 10 | 8 | 99.7% |
| 6000 | 512×416 | 29.5 | 95/106 | 9 | 2 | 100.0% |
| 18500 | Standard | 30.1 | 100/106 | 2 | 0 | 100.0% |
| 18500 | Scene pacing | 32.2 | 80/106 | 0 | 0 | 100.0% |
| 18500 | Frame skipping disabled | 34.2 | 79/107 | 0 | 20 | 98.7% |

Keep 640×480 and allow the engine to skip frames to preserve game speed.
The scene-pacing patch remains optional because its 2D improvement
did not carry over to the intro. The 6000 runs overlapped at 57–64 °C.
The device returned one audio starvation event in each short run.

```sh
scripts/benchmark-device.sh smooth30 6000
scripts/benchmark-device.sh smooth30-native 6000
scripts/benchmark-device.sh smooth30-play 18500
scripts/benchmark-device.sh smooth30-no-skip 18500
scripts/benchmark-device.sh smooth30-pacing 18500
```

For the 18500 runs use the same local `pad-test.txt` on the handheld.
Use `FFX_BENCH_BINARY` to select an alternate private build for the
pacing test. The script runs the candidate in the test directory and
restores the original launcher. The optional `FFX_BENCH_VBL` sets the
length of the run. Raw data and snapshots stay outside the repository.

## 30 FPS recovery

The [recovery patch](patches/fast-recovery.patch) reduces the first
retry delay after a missed image at 30 FPS, provided the engine is
otherwise keeping up. Repeated failures still increase the delay.
It is a separate build option from scene pacing.

| Start and interval | Build | Mean FPS | 29–31 FPS | Below 28 FPS | Mean PAL speed |
| --- | --- | ---: | ---: | ---: | ---: |
| 6000, 6250–14490 | Standard | 29.5 | 278/319 | 33 | 99.9% |
| 6000, 6250–14490 | Fast recovery | 29.5 | 282/320 | 32 | 100.0% |
| 6000, 12118–13000 | Standard | 26.9 | 17/34 | 17 | 99.7% |
| 6000, 12118–13000 | Fast recovery | 28.7 | 29/34 | 5 | 100.0% |
| 10000, 10250–12990 | Standard | 29.9 | 101/106 | 1 | 100.0% |
| 10000, 10250–12990 | Fast recovery | 29.9 | 100/106 | 2 | 100.0% |
| 18500, 18750–21490 | Standard | 30.1 | 100/106 | 2 | 100.0% |
| 18500, 18750–21490 | Fast recovery | 30.1 | 103/106 | 0 | 100.1% |

At the map change in the longer run the estimated recovery time fell from
8.5 to 2.1 seconds. Both builds still had a 2 FPS loading sample. The
candidate also had an earlier 8.8-second fallback during the intro, so
the whole-run average stayed flat. The shorter run reached the same map
without a fallback in either build. The benefit depends on the load
at the transition. Recovery times use the nearest preceding PERF sample
for each state change and have roughly half-second resolution.
In Zanarkand the new build stayed at 28–31 FPS. Its skipped count
at frame 1500 was 253, close to the standard build's 251. The
RG40XX-H now uses the fast-recovery build with scene pacing disabled.

```sh
FFX_BENCH_VBL=8500 scripts/benchmark-device.sh smooth30 6000
FFX_FAST_RECOVERY=1 scripts/build.sh /path/to/disc.iso
FFX_BENCH_VBL=8500 scripts/benchmark-device.sh smooth30-recovery 6000
scripts/benchmark-device.sh smooth30-recovery 18500
```

## Audio comparison on the RG40XX-H

Both runs used the fast-recovery build, the same opening snapshot and
the 180 ms audio buffer target. PipeWire showed one 48 kHz stereo
stream from ffx-play. The comparison covers 1,250 VBlanks (25 seconds).
The engine reports the mean queue across the whole run, including startup.
The speed and FPS values use the usual +250 to +1240 sample window.

| Audio clock | Mean FPS | PAL speed | Mean queue | Buffer flushes | Removed frames |
| --- | ---: | ---: | ---: | ---: | ---: |
| On | 28.1 | 99.7% | 192.3 ms | 0 | 0 |
| Off | 28.0 | 100.0% | 319.3 ms | 0 | 0 |

With the clock on, WSOLA recorded 162 joins outside the exact continuation
of the signal. With the clock off, the output bypasses WSOLA. This test
measures timing and queue depth. Listening is needed to evaluate the
reported echo. The direct path added about 127 ms of queued audio.

```sh
FFX_BENCH_VBL=1250 scripts/benchmark-device.sh smooth30-audio-clock 6000
FFX_BENCH_VBL=1250 scripts/benchmark-device.sh smooth30-audio-direct 6000
```

## Zanarkand checkpoints

The RG40XX-H loaded all three checkpoints with the fast-recovery build.
For a repeatable comparison, start a run with the private snapshot in
`/userdata/system/openfayth-test/states-check/snap_play_<frame>.bin`.
The player menu uses separate copies with preview images. The test
runner uses the originals so that changing a save in the menu does
not affect later measurements.

| Frame | Scene | Test |
| --- | --- | --- |
| 16500 | Tidus at the start of the gangway | `scripts/benchmark-device.sh smooth30 16500` |
| 18500 | Zanarkand waterfront | `scripts/benchmark-device.sh smooth30-play 18500` |
| 20500 | Interaction with the fans | `scripts/benchmark-device.sh smooth30 20500` |

Only the scripted route needs the local `pad-test.txt`. The two other
commands start without scripted input. Keep the handheld idle before
launching a benchmark.
