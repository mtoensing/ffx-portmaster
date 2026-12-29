# Credits and third-party licences

OpenFayth is distributed under GPL-3.0-or-later (`LICENSE`).

## PS2Recomp

<https://github.com/ran-j/PS2Recomp>, by ran-j and contributors, GNU General Public License v3.

`crates/ps2-rt` contains Rust ports of parts of its runtime: vector unit 1, vertical interface, multimedia instructions,
input/output processor interface and system calls. The files concerned name their origin in their header.

## ffxdecomp

Decompilation of Final Fantasy X by Chris Hasiński and contributors, MIT licence. `tools/overlays.py` contains functions
copied from its tools, and many function names, structures and descriptions of the game's behaviour used in
`crates/ffx-rewritten`, `crates/ffx-engine` and `crates/ffx-sound` come from it.

```
MIT License

Copyright (c) 2026 Chris Hasiński and contributors

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE.
```

## 16:9 display

The three constants changed for the 16:9 display (`crates/ps2-emit/src/code_patches.rs`) come from the widescreen patch of
the PCSX2 community for `SCES-50491` (CRC `A39517AE`).

## PCSX2

<https://pcsx2.net>, by the PCSX2 team, GPL-3.0+ (GPL-2.0 for the MPEG tables, themselves from libmpeg2 by Aaron Holtzman,
Michel Lespinasse and others).

- Tables copied from it: graphics memory layout (`crates/ps2-rt/src/gs_tables.rs`, `crates/ffx-assets/src/tables.rs`, from
  `GSTables.cpp`), MPEG-2 variable-length codes (`crates/ffx-fmv/src/tables.rs`, from `mpeg2_vlc.h`).
- Behaviour written in Rust after its sources: vertical interface, graphics memory transfers, floating-point rules,
  controller protocol (`vif.rs`, `gs*.rs`, `padman.rs` and parts of `lib.rs` in `crates/ps2-rt`).
- `crates/p2s-import` reads its save state format.
- It was the reference for comparisons of the picture and the sound.

## AMD FidelityFX Super Resolution 1

<https://github.com/GPUOpen-Effects/FidelityFX-FSR>, Advanced Micro Devices, Inc., MIT licence
(`LICENSES/MIT-FidelityFX-FSR.txt`). The upscaling and sharpening shaders in `crates/ffx-engine/src/post.wgsl` are
adapted from it.

## Texture packs

Texture names are computed the way PCSX2 does (GPL-3.0+), so that packs made for it can be used. The hash is XXH3, by
Yann Collet, through the `twox-hash` library. No pack is included.

## Fonts

| Font | Licence | Text |
|---|---|---|
| Barlow Semi Condensed, Cabin Condensed, Chakra Petch, Electrolize, M PLUS Rounded 1c, Rajdhani, Share Tech | SIL Open Font License 1.1 | `crates/ffx-engine/fonts/LICENSE-*.txt` |
| Ubuntu Condensed | Ubuntu Font Licence 1.0 | `crates/ffx-engine/fonts/LICENSE-ubuntucondensed.txt` |
| DejaVu Sans | Bitstream Vera / DejaVu licence | `game/ffx-play/src/launcher/fonts/LICENSE-DejaVu.txt` |

## Libraries

Rust libraries are downloaded by Cargo and keep their own licences; the main ones are wgpu, fontdue, libloading, png, twox-hash
and ruzstd. `cargo metadata` lists them all. SDL2 (zlib licence) is loaded at run time and is not included in this repository; an Android package built with
`android/build_apk.sh` bundles it, with its licence text.

## OpenFayth Setup

The released program (`tools/setup/app`) carries, unmodified: the Rust compiler, Cargo and standard libraries
(MIT or Apache-2.0, <https://www.rust-lang.org>), [Zig](https://ziglang.org) 0.13.0 (MIT, with the licences of the C
libraries it holds), [SDL2](https://libsdl.org) (zlib licence; the Linux library as packaged by
[pysdl2-dll](https://github.com/a-hurst/pysdl2-dll)) and the Rust libraries of the game, with their sources and licences.

The Android application is signed with [p256](https://github.com/RustCrypto/elliptic-curves) (MIT or Apache-2.0, RustCrypto).
Its linker mode (`src/linker.rs`) handles the differences between GCC and `zig cc` that
[cargo-zigbuild](https://github.com/rust-cross/cargo-zigbuild) (MIT, by messense and contributors) documents; the code is
our own.
