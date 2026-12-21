"""Bounded Sprint 8 planning checks. No dispositions, runtime edits or player saves."""
import csv
import hashlib
import json
from collections import deque
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
DIRECTIONS = "NESW"
STEPS = [(0,-1),(1,0),(0,1),(-1,0)]


def ledger(name):
    with (ROOT / "docs/s05" / (name + ".csv")).open(encoding="utf-8-sig") as source:
        records = list(csv.DictReader(source))
    result = {(int(r["x"]),int(r["y"]),DIRECTIONS.index(r["direction"])): r for r in records}
    assert len(result) == len(records)
    return result


def geography():
    current = json.loads((ROOT / "data/maps/city.json").read_text(encoding="utf-8-sig"))["cells"]
    history = ledger("current-city-faces")
    comparison = ledger("candidate-st-face-comparison")
    holds = ledger("review-dispositions")
    faces = {}
    for k, row in comparison.items():
        x,y,d = k
        faces[k] = current[f"{x},{y}"]["edges"][d], int(row["candidate_nibble"])
    band = [k for k in faces if 8 <= k[1] <= 15]
    assert len(band) == 2048
    special = earlier = differences = prior = 0
    for k in band:
        x,y,d = k
        a,b = faces[k]
        assert a == int(history[k]["raw_edge"]) == int(comparison[k]["current_raw_edge"])
        dx,dy = STEPS[d]
        opposite = faces.get((x+dx,y+dy,(d+2)%4))
        earlier += opposite is None or opposite[1] != b or a != b or b not in (0,13)
        special += opposite != (a,b) or a != b or b not in (0,13)
        differences += a != b
        prior += history[k]["audit_status"] == "not_resolved_by_image"
    print("S133 exceptions, differences, prior:",special,differences,prior)
    assert (earlier,special,differences,prior) == (235,245,68,43)
    # Source-side routing only. Exclude service transitions and any proposed patches.
    queue = deque([(35,36)])
    distance = {(35,36):0}
    while queue:
        x,y = queue.popleft()
        for d,(dx,dy) in enumerate(STEPS):
            other = x+dx,y+dy
            if other in distance or f"{other[0]},{other[1]}" not in current: continue
            if faces[x,y,d][0] in range(8):
                distance[other] = distance[x,y]+1
                queue.append(other)
    keys = "25,8W 16,1S 16,2N 16,2S 5,7E 6,7E 6,7W 5,8E 6,8E 6,8W 16,12N 16,12E 16,12S 16,12W 16,13N".split()
    for label in keys:
        x,y = map(int,label[:-1].split(","))
        k = x,y,DIRECTIONS.index(label[-1])
        assert faces[k] == (int(holds[k]["current_raw_edge"]),int(holds[k]["candidate_value"]))
        print(label,faces[k],distance.get((x,y),"unreached"))


def alcohol():
    from probe_s123_metabolism import prepared
    module = (ROOT / "tools/reference/s29-verified/module-05.bin").read_bytes()
    assert hashlib.sha256(module).hexdigest() == "8dcd198113217567d412f50af3ce7b2dd33a8981d14a8cde5b8545b319e56190"
    # Blood, temporary transfer, rate, intestine. A single supplied quarter tick.
    for before, expected in [
        ((2,0,0,0),(0,0,0,0)), ((10,0,1,2),(9,2,2,0)),
        ((10,0,2,2),(9,2,0,0)), ((254,0,0,4),(252,4,1,3)),
        ((0,0,0,2),(0,0,0,0)), ((10,0,0,4),(11,4,1,3))]:
        p = prepared()
        for i,value in enumerate(before):
            p.write(0x18ba+i,value)
        p.fragment(0x1e50,0x1e94)
        after = tuple(p.read(0x18ba+i) for i in range(4))
        print(before,after)
        assert after == expected
    # Observe the status word only. No claim about presentation or refusal.
    for blood, expected_code in [(19,130),(20,143),(21,143),(39,143),(40,156),(41,156)]:
        p = prepared()
        p.write(0x1897,20)
        p.write(0x18ba,blood)
        p.fragment(0x203c,0x2066)
        assert p.read(0xf10,2) == expected_code
        print("blood, status",blood,expected_code)


if __name__ == "__main__":
    geography()
    alcohol()
