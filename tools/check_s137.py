"""Independent S137 verifier. Standard library only, no generator or GDI dependency."""
import csv
import hashlib
import json
import zlib
from collections import Counter
from pathlib import Path

root = Path(__file__).resolve().parents[1]
docs = root / "docs"


def raster(row_count=770):
    png = (root / "assets/documentation/kroah-city-st-v2/Map.png").read_bytes()
    assert hashlib.sha256(png).hexdigest() == "6f90a1f6ad1da0dabb53b5242f3e112c52dc66f9d273fb684208ae732c8af835"
    pos = 8
    compressed = bytearray()
    while pos < len(png):
        size = int.from_bytes(png[pos:pos+4], "big")
        if png[pos+4:pos+8] == b"IDAT":
            compressed.extend(png[pos+8:pos+8+size])
        pos += size + 12
    raw = zlib.decompress(compressed)
    assert len(raw) == 1024 * 4097
    # Reverse PNG scanline filters for this pinned 8-bit RGBA image.
    above = bytes(4096)
    lines = []
    for start in range(0, 4097*row_count, 4097):
        mode = raw[start]
        line = bytearray(raw[start+1:start+4097])
        for i, value in enumerate(line):
            a = line[i-4] if i >= 4 else 0
            b = above[i]
            c = above[i-4] if i >= 4 else 0
            if mode == 4:
                p = a + b - c
                predictor = min((a,b,c), key=lambda n: abs(p-n))
            else:
                predictor = (0,a,b,(a+b)//2)[mode]
            line[i] = (value + predictor) % 256
        lines.append(line)
        above = line
    return lines


def load(name):
    with (docs / name).open(encoding="utf-8-sig", newline="") as stream:
        records = list(csv.DictReader(stream))
    result = {(int(r["x"]),int(r["y"]),r["direction"]): r for r in records}
    assert len(result) == len(records)
    return result


def check():
    pixels = raster()
    module = (root / "tools/reference/s29-verified/module-05.bin").read_bytes()
    block = module[0x34a4:0x74a4]
    assert hashlib.sha256(block).hexdigest() == "bfc7e7e49cd38f0b8e3d33496b0f8bf6edd48aecda0e6e6a25c1a354e1ea5d0d"
    world = json.loads((root / "data/maps/city.json").read_text(encoding="utf-8-sig"))["cells"]
    history = load("s05/current-city-faces.csv")
    comparison = load("s05/candidate-st-face-comparison.csv")
    rows = load("S137_FACES.csv")
    directions = "NESW"
    universe = {(x,y,d) for x in range(64) for y in range(64) for d in directions}
    assert set(history) == set(comparison) == universe
    assert set(rows) == {k for k in universe if 40 <= k[1] <= 47}
    previous = {k for k in universe if history[k]["audit_status"] == "not_resolved_by_image"}
    assert len(previous) == 144 and not previous.intersection(rows)
    assert all(history[k]["audit_status"] == "not_yet_compared_to_ST"
               and comparison[k]["canonical_image_face_status"] == "not_yet_verified"
               for k in universe - previous)
    assert all(comparison[k]["canonical_image_face_status"] == "not_resolved_by_image" for k in previous)
    assert len(previous.union(rows)) == 2192 and len(universe - previous - rows.keys()) == 14192
    assert len({k[:2] for k in rows}) == 512
    print("Distinct cells with any prior or new evidence:", len({k[:2] for k in previous.union(rows)}))
    changed = set()
    values = {}
    for k in universe:
        x,y,d = k
        i = directions.index(d)
        now = world[f"{x},{y}"]["edges"][i]
        offset = 4*(64*y+x)
        candidate = (int.from_bytes(block[offset:offset+2], "big") >> (8,12,0,4)[i]) & 15
        assert int(comparison[k]["candidate_nibble"]) == candidate
        assert comparison[k]["current_raw_edge"] == history[k]["raw_edge"]
        if int(history[k]["raw_edge"]) != now:
            changed.add(k)
        values[k] = now, candidate
    assert changed == {(10,30,"S"),(10,31,"N"),(11,31,"E"),(12,31,"W"),
                       (10,32,"E"),(11,32,"W"),(26,34,"S"),(26,35,"N")}
    counts = Counter()
    for k, row in rows.items():
        x,y,d = k
        i = directions.index(d)
        dx,dy = [(0,-1),(1,0),(0,1),(-1,0)][i]
        back = x+dx,y+dy,"SWNE"[i]
        face = values[k]
        reverse = values.get(back)
        assert row["historical"] == history[k]["raw_edge"]
        assert (int(row["current"]),int(row["candidate"])) == face
        assert (row["reverse_current"],row["reverse_candidate"]) == (
            tuple(map(str,reverse)) if reverse else ("",""))
        assert all(row[field] for field in ("limitation","impact","next","owner","runtime"))
        category = "edge" if not reverse else "internal" if back in rows else "adjacent"
        counts[category] += 1
        if back in rows:
            assert rows[back]["strip_hash"] == row["strip_hash"]
        left,top = 16*x+max(dx,0)*16,16*y+max(dy,0)*16
        assert row["boundary"] == f"{left},{top}"
        strip = []
        for t in range(3,13):
            for n in range(-1,2):
                u,v = (left+n,top+t) if dx else (left+t,top+n)
                rgba = pixels[v][4*u:4*u+4] if 0 <= u < 1024 else None
                strip.append((rgba[3:]+rgba[:3]).hex().upper() if rgba else "outside")
        assert hashlib.sha256(".".join(strip).encode()).hexdigest()[:10] == row["strip_hash"]
        pale = strip.count("FFD0D0B0")
        pink = strip.count("FFB07070")
        if not reverse:
            expected = "outside supported interpretation"
            assert "outside" in strip
        elif k == (34,46,"W"):
            assert face == (5,13) and reverse == (13,13) and pale == 20
            expected = "discrepancy"
        elif (pale == 20 and face == reverse == (13,13)) or (
                pale == pink == 0 and face == reverse == (0,0)):
            expected = "verified match"
        else:
            expected = "image unresolved"
        assert row["claim"] == expected, k
        assert int(row["exception"]) == int(face != reverse or face not in [(0,0),(13,13)])
    assert counts == {"internal":1904,"adjacent":128,"edge":16}
    assert Counter(r["claim"] for r in rows.values()) == {
        "verified match":1870, "image unresolved":161, "outside supported interpretation":16, "discrepancy":1}
    assert {k:r["owner"] for k,r in rows.items() if int(r["current"]) > 13} == {
        (35,40,"N"):"#92",(32,41,"N"):"#71",(32,42,"E"):"#129",(4,43,"S"):"#120",
        (9,43,"S"):"#67",(32,43,"S"):"#80",(55,46,"N"):"#95",(25,47,"S"):"#91"}
    assert len({r["strip_hash"] for r in rows.values()}) == 33
    assert sum(int(r["exception"]) for r in rows.values()) == 178
    assert rows[9,44,"N"]["owner"] == "#67" and rows[33,46,"E"]["owner"] == "#180"
    # Route screen only. Do not cross the inn service edge or assume it works.
    x,y = 35,36
    path = "SWWWWWWWWWWWWWWWWWWSWSWSWWWSSSWWW"
    assert len(path) == 33
    for direction in path:
        assert values[x,y,direction][0] in (0,3)
        x -= direction == "W"
        y += direction == "S"
    assert (x,y) == (9,43) and values[x,y,"S"] == (28,3)
    print("S137 verified 2048 directions, 33 patterns")
    print(counts, Counter(k[1] for k,r in rows.items() if r["exception"] == "1"))


if __name__ == "__main__":
    check()
