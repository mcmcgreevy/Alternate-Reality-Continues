"""Review NW-origin City rows 40..47. Run with Python on Windows from any directory."""
import csv
import hashlib
import json
import subprocess
from collections import Counter, defaultdict
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
DOC = ROOT / "docs"
MAP = ROOT / "assets/documentation/kroah-city-st-v2/Map.png"
assert hashlib.sha256(MAP.read_bytes()).hexdigest() == "6f90a1f6ad1da0dabb53b5242f3e112c52dc66f9d273fb684208ae732c8af835"
# Decode the immutable raster via Windows GDI+. Return only the rows bordering the band.
pixels = subprocess.check_output(["powershell.exe", "-NoProfile", "-Command", """
Add-Type -AssemblyName System.Drawing
$image = [Drawing.Bitmap]::FromFile((Resolve-Path 'assets/documentation/kroah-city-st-v2/Map.png').Path)
$rect = [Drawing.Rectangle]::new(0,639,1024,131)
$buffer = $image.LockBits($rect,1,[Drawing.Imaging.PixelFormat]::Format32bppArgb)
if ($buffer.Stride -ne 4096) {throw 'unexpected stride'}
$bytes = [byte[]]::new(4096*131)
[Runtime.InteropServices.Marshal]::Copy($buffer.Scan0,$bytes,0,$bytes.Length)
$image.UnlockBits($buffer)
$image.Dispose()
[Console]::OpenStandardOutput().Write($bytes,0,$bytes.Length)
"""], cwd=ROOT)
assert len(pixels) == 4096 * 131


def read(name):
    with (DOC / name).open(encoding="utf-8-sig", newline="") as stream:
        return list(csv.DictReader(stream))


def key(row):
    return int(row["x"]), int(row["y"]), row["direction"]


def index(name):
    rows = read("s05/" + name + ".csv")
    result = {key(row): row for row in rows}
    assert len(rows) == len(result) == 16384
    return result


def strip(x, y, direction):
    left = 16 * (x + (direction == "E"))
    top = 16 * (y + (direction == "S"))
    colors = []
    for tangent in range(3, 13):
        for offset in (-1, 0, 1):
            dx, dy = (offset, tangent) if direction in "EW" else (tangent, offset)
            pos = ((top + dy - 639) * 1024 + left + dx) * 4
            colors.append(pixels[pos:pos+4][::-1].hex().upper() if 0 <= left+dx < 1024 else "outside")
    return f"{left},{top}", colors


def digest(colors):
    return hashlib.sha256(".".join(colors).encode()).hexdigest()[:10]


ledger = index("current-city-faces")
comparison = index("candidate-st-face-comparison")
world = json.loads((ROOT / "data/maps/city.json").read_text(encoding="utf-8-sig"))["cells"]
directions = dict(N=(0,-1,"S"), E=(1,0,"W"), S=(0,1,"N"), W=(-1,0,"E"))

def opposite(x, y, direction):
    dx, dy, reverse = directions[direction]
    return x+dx, y+dy, reverse


def codes(k):
    if k not in ledger:
        return None, None
    x, y, direction = k
    return world[f"{x},{y}"]["edges"]["NESW".index(direction)], int(comparison[k]["candidate_nibble"])


def band(last):
    for y in range(40, last+1):
        for x in range(64):
            for direction in directions:
                yield x, y, direction

# Reviewed pattern families. Pale double line, unbroken fill/grid, central
# pink inset, and off-center marks are distinct even on colored terrain.
families = {
    "continuous pale line": "f8e9813932 84c2dcc217 368bfc30c2 d0d863afb9 edaf3e1b2f a403bb05d0 a691f42811 a4af32344b 8341a530ee 7b5bb81a42",
    "grid or fill without pale line": "c75f9b6057 4750da7b67 58358c0684 a72eca7430 3fe851c9b4 f5d3169749 9ef8df6fd0 cd8978b606 ef0041e575 0aef680d1b",
    "centered door mark": "fabdd72ac0",
    "offset door mark": "184123a5f7 2b971a79cc 100e52977d",
    "partial pale line": "8a08f82264 dde5ec97a0 c4074b6291 0ec799829f 34937ddcda a1fc3235b9",
    "clipped": "4502b3af48 6835167a2f 7ed935e924",
}
patterns = {h: label for label, hashes in families.items() for h in hashes.split()}
services = {key(row): row for row in read("s05/service-entry-correspondence.csv")}
owners = {cell: "#" + row["issue"] for row in read("s05/identity-inventory.csv")
          for cell in row["cells"].split(";")}
runtime = {0: "ordinary route", 13: "blocked", 3: "examinable door", 5: "examinable concealed",
           29: "City tavern examination", 27: "shop code", 28: "inn code",
           32: "guild code", 33: "healer code"}


def assess(k, reverse, pattern):
    current, candidate = codes(k)
    other, other_candidate = codes(reverse)
    if other is None:
        assert pattern == "clipped"
        return ("outside supported interpretation", "missing exterior pixels and cell",
                "no destination", "verify bounds before movement", "#12")
    if (34,46,"W") in (k, reverse):
        return ("discrepancy" if current == 5 else "image unresolved",
                "continuous line cannot settle west examination",
                "possible one-way access", "trace west and east separately before changing", "#180")
    for side in (k, reverse):
        if side in services:
            entry = services[side]
            destination = entry["destination_x"] + "," + entry["destination_y"]
            assert codes(side) == (int(entry["current_service_edge"]), 3)
            return ("image unresolved", "door mark does not encode service dispatch",
                    entry["service"] + (" entry" if side == k else " return"),
                    "walk and trace marker " + entry["marker"] + " at " + destination, owners[destination])
    if (4,46,"S") in (k, reverse):
        return ("image unresolved", "offset mark on healer perimeter",
                "possible secondary exit", "trace both sides of marker 54", "#120")
    if pattern == "continuous pale line" and current == other == 13:
        return ("verified match", "line only; no side-specific view",
                "wall appearance", "compare first-person wall from source", "#146")
    if pattern == "grid or fill without pale line" and current == other == 0:
        return ("verified match", "no drawn divider; traversal untested",
                "street continuity", "compare first-person street from source", "#146")
    assert current == candidate and other == other_candidate
    if current != other:
        return ("image unresolved", "shared line cannot prove directional behavior",
                runtime[current] + " versus " + runtime[other], "trace approach and return independently", "#12")
    assert pattern == "centered door mark" and current in (3,5)
    return ("image unresolved", "same symbol for 3, 5 and service",
            "visibility and examination", "compare front view before examination", "#146")


def review(last):
    results = []
    for k in band(last):
        x, y, direction = k
        reverse = opposite(*k)
        boundary, colors = strip(*k)
        signature = digest(colors)
        pattern = patterns[signature]
        current, candidate = codes(k)
        other, other_candidate = codes(reverse)
        assert ledger[k]["audit_status"] == "not_yet_compared_to_ST"
        assert current == int(ledger[k]["raw_edge"]) == int(comparison[k]["current_raw_edge"])
        assert ledger[k]["neighbor_opposite_raw_edge"] == ("" if other is None else str(other))
        if other is not None:
            assert opposite(*reverse) == k and strip(*reverse) == (boundary, colors)
        special = current != other or candidate != other_candidate or current != candidate or candidate not in (0,13)
        claim, limit, impact, follow_up, owner = assess(k, reverse, pattern)
        results.append(dict(x=x, y=y, direction=direction, historical=ledger[k]["raw_edge"],
            current=current, candidate=candidate, reverse_current=other, reverse_candidate=other_candidate,
            boundary=boundary, strip_hash=signature, image=pattern, runtime=runtime[current],
            exception=int(special), claim=claim, limitation=limit, impact=impact, next=follow_up, owner=owner))
    return results


def report(rows):
    print(len(rows), sum(r["exception"] for r in rows), Counter(r["claim"] for r in rows),
          Counter(r["image"] for r in rows), Counter(r["owner"] for r in rows))


if __name__ == "__main__":
    import sys
    for sample in read("S137_SAMPLE.csv"):
        boundary, colors = strip(*key(sample))
        assert (boundary, digest(colors)) == (sample["Map.png_boundary"], sample["strip_hash"])
    rows = review(40 if "--first" in sys.argv else 47)
    report(rows)
    if "--first" not in sys.argv:
        assert set(patterns) == {row["strip_hash"] for row in rows}
        with (DOC / "S137_FACES.csv").open("w", newline="", encoding="utf8") as stream:
            writer = csv.DictWriter(stream, fieldnames=rows[0], lineterminator="\n")
            writer.writeheader()
            writer.writerows(rows)
