#!/usr/bin/env python3
"""Read the disc header before expanding a supported CHD in private storage."""
import shutil
import struct
import subprocess
import sys
import tempfile
from pathlib import Path

work = Path(".work").resolve()
sys.path.insert(0, str(work / "OpenFayth/tools"))
from generate import Disc, SUPPORTED, open_disc


def chdman(folder, *args):
    command = ["docker", "run", "--rm", "--network", "none", "-v", f"{folder}:/data",
               "-w", "/data", "ffx-chd-check", "chdman", *args]
    subprocess.run(command, check=True, stdout=sys.stderr)


def copy_header(source, destination):
    # The compressed v5 map is at the end of the CHD. Keep its file offset.
    with source.open("rb") as original, destination.open("wb") as partial:
        header = original.read(124)
        if header[:8] != b"MComprHD" or struct.unpack_from(">I", header, 12)[0] != 5:
            raise SystemExit("Expected a CHD v5 disc image")
        offset = struct.unpack_from(">Q", header, 40)[0]
        if not 124 <= offset < source.stat().st_size:
            raise SystemExit("Invalid CHD map offset")
        original.seek(0)
        partial.write(original.read(32 * 1024 * 1024))
        original.seek(offset)
        partial.seek(offset)
        shutil.copyfileobj(original, partial)
        return struct.unpack_from(">I", header, 60)[0]


def extract(folder, unit, preview):
    args = ["extractdvd", "-i", "disc.chd", "-o", "disc.raw"]
    if preview:
        args += ["-ib", "8388608"]
    chdman(folder, *args)
    raw = folder / "disc.raw"
    iso = folder / "disc.iso"
    if unit == 2048:
        raw.rename(iso)
    elif unit == 2448:
        # MODE1 discs made with created CD images store padded sectors.
        with raw.open("rb") as reader, iso.open("wb") as writer:
            while block := reader.read(2448 * 1024):
                writer.write(b"".join(block[pos:pos + 2048] for pos in range(0, len(block), 2448)))
        raw.unlink()
    else:
        raise SystemExit(f"Unsupported sector size: {unit}")
    return iso


def main():
    source = Path(sys.argv[1]).resolve(strict=True)
    with tempfile.TemporaryDirectory(dir=work) as tmp:
        folder = Path(tmp)
        unit = copy_header(source, folder / "disc.chd")
        preview = extract(folder, unit, True)
        disc = Disc(preview)
        serial = next((name for name in disc.files if name in SUPPORTED), None)
        if not serial:
            open_disc(preview)
            raise SystemExit("Unsupported disc")
        preview.unlink()
        (folder / "disc.chd").unlink()
        if shutil.disk_usage(work).free < 16 * 1024**3:
            raise SystemExit("Allow 16 GiB free for the private CHD conversion")
        shutil.copyfile(source, folder / "disc.chd")
        iso = extract(folder, unit, False)
        open_disc(iso)
        output = work / f"{serial}.iso"
        if output.exists():
            raise SystemExit(f"Existing private image at {output}. Use that ISO directly.")
        iso.rename(output)
        print(output)


if __name__ == "__main__":
    main()
