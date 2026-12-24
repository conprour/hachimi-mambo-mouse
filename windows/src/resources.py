"""Pack the transparent PNG sprites, icon and manifest into a Win32 .res file."""
from pathlib import Path
from struct import pack

build = Path("build")
icon = (build / "square.png").read_bytes()
group = pack("<HHHBBBBHHIH", 0, 1, 1, 0, 0, 0, 0, 1, 32, len(icon), 1)

with (build / "assets.res").open("wb") as out:
    def resource(kind, number, payload):
        out.write(pack("<IIHHHHIHHII", len(payload), 32, 65535, kind, 65535,
                       number, 0, 0x30 if kind else 0, 0, 0, 0))
        out.write(payload)
        out.write(bytes(-len(payload) % 4))

    resource(0, 0, b"")
    resource(3, 1, icon)
    resource(14, 1, group)
    resource(24, 1, Path("src/shushu.manifest").read_bytes())
    resource(10, 101, (build / "frames.bin").read_bytes())
