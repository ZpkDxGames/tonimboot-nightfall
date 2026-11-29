"""Build or inspect the authored OpenCanopy resource overlay (no EFI access)."""
import argparse
import struct
import zlib
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
THEME = ROOT / "theme"
PREVIEW = ROOT / "assets" / "preview.png"
ICONS = {"Apple": 128, "HardDrive": 128, "Windows": 128, "FirmwareSettings": 128,
         "Selected": 144, "Selector": 40, "SetDefault": 40, "ShutDown": 36, "Restart": 36}
TAGS = (b"ic07", b"ic13")

def validate_png(data, dimensions):
    if data[:8] != b"\x89PNG\r\n\x1a\n" or struct.unpack_from(">II", data, 16) != dimensions or data[24:26] != b"\x08\x06":
        raise ValueError("Unexpected PNG dimensions or format")
    offset = 8
    while offset < len(data):
        length, kind = struct.unpack_from(">I4s", data, offset)
        end = offset + 12 + length
        if end > len(data) or zlib.crc32(data[offset+4:end-4]) != struct.unpack_from(">I", data, end-4)[0]:
            raise ValueError("Invalid PNG chunk")
        offset = end
        if kind == b"IEND":
            if offset != len(data):
                raise ValueError("Unexpected trailing PNG payload")
            return
    raise ValueError("Missing IEND")

def pack(images):
    payload = b"".join(struct.pack(">4sI", tag, len(image)+8) + image for tag, image in zip(TAGS, images))
    return struct.pack(">4sI", b"icns", len(payload)+8) + payload

def check():
    allowed = {name + ".icns" for name in (*ICONS, "Background")}
    if {p.name for p in THEME.iterdir()} != allowed:
        raise ValueError("Theme does not contain exactly the expected authored icons")
    for name, size in {**ICONS, "Background": 0}.items():
        data = (THEME / (name + ".icns")).read_bytes()
        if struct.unpack_from(">4sI", data) != (b"icns", len(data)):
            raise ValueError(f"Invalid header: {name}")
        offset = 8
        for scale, tag in enumerate(TAGS, 1):
            kind, length = struct.unpack_from(">4sI", data, offset)
            end = offset + length
            if kind != tag or length <= 8 or end > len(data):
                raise ValueError(f"Invalid icon element: {name}")
            validate_png(data[offset+8:end], (size*scale, size*scale) if size else (1920, 1080))
            offset = end
        if offset != len(data):
            raise ValueError(f"Unexpected trailing icon payload: {name}")
    validate_png(PREVIEW.read_bytes(), (1920, 1080))
    print("Verified 10 ICNS resources at both scale factors and the 1080p preview.")

def build(rendered):
    for name in ICONS:
        data = [(rendered / f"{name}-{scale}x.png").read_bytes() for scale in (1, 2)]
        (THEME / (name + ".icns")).write_bytes(pack(data))
    bg = (rendered / "Background.png").read_bytes()
    (THEME / "Background.icns").write_bytes(pack((bg, bg)))
    PREVIEW.write_bytes((rendered / "Nightfall preview.png").read_bytes())

if __name__ == "__main__":
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument("--build", type=Path, metavar="RENDERED_DIR")
    args = p.parse_args()
    if args.build:
        build(args.build)
    check()
