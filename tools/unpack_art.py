"""Import only known game PNG paths from an optional root art archive."""
from pathlib import Path
from zipfile import ZipFile
from struct import unpack
import shutil
root = Path(__file__).resolve().parents[1]
archive = root / "everhold-art.zip"
if not archive.is_file():
    print("Art archive not present; prototype fallback enabled")
    raise SystemExit(0)
stages = [f"assets/art/stages/{kind}/{level:02d}.png" for kind in ("hall", "farm", "tavern") for level in range(1, 6)]
previews = [f"assets/art/previews/{name}.png" for name in ("town", "world", "edric", "mira", "teren")]
with ZipFile(archive) as z:
    assert len(set(z.namelist())) == len(z.namelist()), "duplicate archive path"
    for name in stages + previews:
        info = z.getinfo(name)
        assert 0 < info.file_size <= (1024*1024 if name in stages else 8*1024*1024), name
        with z.open(info) as inp:
            data = inp.read()
        assert data[:8] == b"\x89PNG\r\n\x1a\n" and data[12:16] == b"IHDR", name
        w,h,depth,color = unpack(">IIBB", data[16:26])
        if name in stages:
            assert (w,h,depth,color) == (320,320,8,6), name
        else:
            assert 0 < w <= 2048 and 0 < h <= 2048, name
        dest = root / name
        dest.parent.mkdir(parents=True, exist_ok=True)
        dest.write_bytes(data)
print("Imported 20 game PNGs; reference files excluded")
