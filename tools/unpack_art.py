"""Import only known game PNG paths from an optional root art archive."""
from pathlib import Path
from zipfile import ZipFile
from struct import unpack
root = Path(__file__).resolve().parents[1]
archive = root / "everhold-art.zip"
stages = [f"assets/art/stages/{kind}/{level:02d}.png" for kind in ("hall", "farm", "tavern") for level in range(1, 6)]
previews = [f"assets/art/previews/{name}.png" for name in ("town", "world", "edric", "mira", "teren")]
game_pngs = stages + previews


def limit(name):
    return 1024 * 1024 if name in stages else 8 * 1024 * 1024


def validate(name, data):
    assert 0 < len(data) <= limit(name), name
    assert data[:8] == b"\x89PNG\r\n\x1a\n" and data[12:16] == b"IHDR", name
    w, h, depth, color = unpack(">IIBB", data[16:26])
    if name in stages:
        assert (w, h, depth, color) == (320, 320, 8, 6), name
    else:
        assert 0 < w <= 2048 and 0 < h <= 2048, name


if not archive.is_file():
    present = [name for name in game_pngs if (root / name).is_file()]
    if not present:
        print("Game PNGs not present; prototype fallback enabled")
        raise SystemExit(0)
    assert len(present) == len(game_pngs), "incomplete set of game PNGs"
    for name in present:
        source = root / name
        assert source.stat().st_size <= limit(name), name
        validate(name, source.read_bytes())
    print("Validated 20 checked-in game PNGs; no art archive required")
    raise SystemExit(0)

with ZipFile(archive) as z:
    assert len(set(z.namelist())) == len(z.namelist()), "duplicate archive path"
    for name in game_pngs:
        info = z.getinfo(name)
        assert 0 < info.file_size <= limit(name), name
        with z.open(info) as inp:
            data = inp.read()
        validate(name, data)
        dest = root / name
        dest.parent.mkdir(parents=True, exist_ok=True)
        dest.write_bytes(data)
print("Imported 20 game PNGs; reference files excluded")
