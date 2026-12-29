#!/usr/bin/env python3
"""Build a PortMaster archive solely from the public launcher and metadata."""
from pathlib import Path
import json
import struct
import xml.etree.ElementTree as ET
import zipfile

ROOT = Path(__file__).resolve().parents[1]
PORT = ROOT / "portmaster"
OUTPUT = ROOT / "dist" / "openfayth.zip"
FILES = [
    "OpenFayth.sh", "README.md", "port.json", "gameinfo.xml", "cover.png",
    "openfayth/licenses/OpenFayth-GPL-3.0.txt",
    "openfayth/licenses/OpenFayth-CREDITS.md",
    "openfayth/licenses/MIT-ffxdecomp.txt",
    "openfayth/licenses/MIT-FidelityFX-FSR.txt",
    "openfayth/licenses/LICENSE.APACHE",
    "openfayth/licenses/LICENSE.MIT",
]


def main():
    metadata = json.loads((PORT / "port.json").read_text())
    if metadata["name"] != OUTPUT.name or metadata["items"] != ["OpenFayth.sh", "openfayth/"]:
        raise ValueError("PortMaster manifest does not match the archive")
    info = ET.parse(PORT / "gameinfo.xml")
    if info.findtext("game/path") != "./OpenFayth.sh" or info.findtext("game/image") != "./openfayth/cover.png":
        raise ValueError("Invalid launcher or cover reference")
    files = FILES.copy()
    screenshot = PORT / "screenshot.png"
    if screenshot.is_file():
        with screenshot.open("rb") as stream:
            header = stream.read(24)
        if header[:8] != b"\x89PNG\r\n\x1a\n" or struct.unpack(">II", header[16:24]) != (640, 480):
            raise ValueError("Expected a 640×480 PNG")
        files.append(screenshot.name)
    else:
        print("Local test package. The submission still needs an authorized 640×480 screenshot.")
    if any((PORT / name).is_symlink() for name in files):
        raise ValueError("Package inputs must be regular files")
    for name in ("openfayth/licenses/LICENSE.MIT", "openfayth/licenses/LICENSE.APACHE"):
        if (PORT / name).stat().st_size < 1000:
            raise ValueError(f"Missing license text: {name}")
    OUTPUT.parent.mkdir(exist_ok=True)
    with zipfile.ZipFile(OUTPUT, "w", compression=zipfile.ZIP_DEFLATED) as archive:
        for name in files:
            archive.write(PORT / name, name)
    with zipfile.ZipFile(OUTPUT) as archive:
        if archive.testzip() or archive.namelist() != files:
            raise OSError("Archive verification failed")
    print(OUTPUT)


if __name__ == "__main__":
    main()
