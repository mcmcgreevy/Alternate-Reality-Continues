"""Independent GDI+ and module check for the pilot, S133 or S134."""
import argparse
import csv
import hashlib
import json
import subprocess
from collections import Counter
from pathlib import Path

root = Path(__file__).resolve().parents[1]
parser = argparse.ArgumentParser(description=__doc__)
scope = parser.add_mutually_exclusive_group()
scope.add_argument('--band', action='store_true', help='S133 rows 8–15')
scope.add_argument('--s134', action='store_true', help='S134 rows 16–23')
args = parser.parse_args()
full = args.band or args.s134
first = 16 if args.s134 else 8
last = first + 7 if full else first
first_pixel = first*16-1
final_pixel = (last+1)*16+1
assert hashlib.sha256((root / 'assets/documentation/kroah-city-st-v2/Map.png').read_bytes()).hexdigest() == '6f90a1f6ad1da0dabb53b5242f3e112c52dc66f9d273fb684208ae732c8af835'
raw = subprocess.check_output(['powershell.exe', '-NoProfile', '-Command', """
Add-Type -AssemblyName System.Drawing
$map = [Drawing.Bitmap]::FromFile((Resolve-Path 'assets/documentation/kroah-city-st-v2/Map.png').Path)
try {
    foreach ($y in FIRST_PIXEL..LAST_PIXEL) {
        $line = foreach ($x in 0..1023) { $map.GetPixel($x,$y).ToArgb().ToString('X8') }
        [Console]::WriteLine($line -join '')
    }
} finally { $map.Dispose() }
""".replace('FIRST_PIXEL', str(first_pixel)).replace('LAST_PIXEL', str(final_pixel))], cwd=root).decode().splitlines()
assert len(raw) == final_pixel-first_pixel+1 and all(len(line) == 8192 for line in raw)
block = (root / 'tools/reference/s29-verified/module-05.bin').read_bytes()[0x34a4:0x74a4]
assert hashlib.sha256(block).hexdigest() == 'bfc7e7e49cd38f0b8e3d33496b0f8bf6edd48aecda0e6e6a25c1a354e1ea5d0d'
cells = json.loads((root / 'data/maps/city.json').read_text(encoding='utf-8-sig'))['cells']


def load(path):
    with (root / 'docs' / path).open(encoding='utf-8-sig') as stream:
        rows = list(csv.DictReader(stream))
    table = {(int(r['x']), int(r['y']), r['direction']): r for r in rows}
    assert len(table) == len(rows)
    return table


def pair(x, y, i):
    if x not in range(64):
        return '', ''
    byte = block[(64*y+x)*4 + i//2]
    return str(cells[f'{x},{y}']['edges'][i]), str((byte >> (4*(i%2))) & 15)


rows = load('S134_FACES.csv' if args.s134 else 'S133_FACES.csv' if full else 'S133_ROW8.csv')
history = load('s05/current-city-faces.csv')
comparison = load('s05/candidate-st-face-comparison.csv')
assert set(rows) == {(x,y,d) for x in range(64) for y in range(first,last+1) for d in 'NESW'}
assert set(history) == set(comparison) == {(x,y,d) for x in range(64) for y in range(64) for d in 'NESW'}
prior = {k for k,r in history.items() if r['audit_status'] == 'not_resolved_by_image'}
assert len(prior) == 144 and len(prior & rows.keys()) == (30 if args.s134 else 43 if full else 7)
changed = set()
for k,h in history.items():
    x,y,d = k
    current,candidate = pair(x,y,'NESW'.index(d))
    assert comparison[k]['candidate_nibble'] == candidate
    assert comparison[k]['current_raw_edge'] == h['raw_edge']
    if current != h['raw_edge']:
        changed.add(k)
    if k not in prior:
        assert h['audit_status'] == 'not_yet_compared_to_ST'
assert changed == {(10,30,'S'),(10,31,'N'),(11,31,'E'),(12,31,'W'),
                   (10,32,'E'),(11,32,'W'),(26,34,'S'),(26,35,'N')}
previous_band = load('S137_FACES.csv')
assert len(previous_band) == 2048 and not (set(previous_band) & (prior | set(rows)))
if args.s134:
    earlier = load('S133_FACES.csv')
    assert len(earlier) == 2048 and not (set(earlier) & (set(previous_band) | set(rows)))
    previous_band.update(earlier)
union = prior | set(previous_band) | set(rows)
assert len(union) == (6215 if args.s134 else 4197 if full else 2441)
pair_counts = Counter()
counts = Counter()
for k,r in rows.items():
    x,y,d = k
    i = 'NESW'.index(d)
    dx,dy = [(0,-1),(1,0),(0,1),(-1,0)][i]
    reverse = (x+dx,y+dy,'SWNE'[i])
    if reverse in rows:
        assert rows[reverse]['strip_hash'] == r['strip_hash']
        pair_counts['internal'] += 1
    else:
        pair_counts['adjacent' if reverse in history else 'limit'] += 1
        if reverse in previous_band:
            assert previous_band[reverse]['strip_hash'] == r['strip_hash']
    assert pair(x,y,i) == (r['current'], r['candidate'])
    assert pair(x+dx,y+dy,(i+2)%4) == (r['reverse_current'],r['reverse_candidate'])
    assert history[k]['raw_edge'] == r['historical'] == r['current']
    assert r['prior'] == history[k]['audit_status']
    if r['current'] == '29':
        assert (x+dx,y+dy) not in ((39,33),(39,34))
        assert r['runtime'] == 'tavern code, no active entry'
    assert all(r[f] for f in ('runtime','limitation','impact','owner','next'))
    left,top = 16*x+max(0,16*dx),16*y+max(0,16*dy)
    assert r['boundary'] == f'{left},{top}'
    strip = []
    for t in range(3,13):
        for n in (-1,0,1):
            u,v = (left+n,top+t) if dx else (left+t,top+n)
            strip.append(raw[v-first_pixel][8*u:8*u+8] if 0 <= u < 1024 else 'outside')
    assert hashlib.sha256('.'.join(strip).encode()).hexdigest()[:10] == r['strip_hash']
    if args.s134:
        # Count actual colors independently of the signature lookup table.
        pale = strip.count('FFD0D0B0')
        pink = strip.count('FFB07070')
        if 'outside' in strip:
            image = 'clipped'
        elif pink:
            assert pink in (6,12,18)
            image = 'centered door mark' if pink == 18 else 'offset door mark'
        elif pale:
            image = 'continuous pale line' if pale == 20 else 'partial pale line'
        elif strip.count('FFB0B0B0') == 20:
            image = 'continuous grey stripe'
        else:
            image = 'grid or fill without pale line'
        assert r['image'] == image, (k, image, r['image'])
    values = {r[f] for f in ('current','candidate','reverse_current','reverse_candidate')}
    if 'outside' in strip:
        expected = 'outside supported interpretation'
    elif values == {'0'} and not {'FFD0D0B0','FFB07070'}.intersection(strip):
        expected = 'verified match'
    elif values == {'13'} and strip.count('FFD0D0B0') == 20:
        expected = 'verified match'
    elif k in {(5,8,'E'),(6,8,'E'),(25,8,'W'),(26,9,'E'),(16,12,'N'),
               (16,12,'E'),(16,12,'W'),(16,13,'N'),(17,16,'E'),(59,16,'S'),
               (52,22,'E'),(53,22,'E'),(53,22,'W')}:
        expected = 'discrepancy'
    else:
        expected = 'image unresolved'
    assert r['claim'] == expected
    assert int(r['exception']) == int(expected != 'verified match')
    counts[expected] += 1
print(counts, 'reviewed union',len(union),'distinct cells',len({k[:2] for k in union}))
if args.s134:
    for (x,y), marker_type in { (18,16):(56,8), (59,17):(47,6), (53,22):(48,0),
                                (20,20):(29,4), (21,20):(29,4) }.items():
        offset = 4*(64*y+x)
        assert (block[offset+2],block[offset+3] & 31) == marker_type
    assert rows[17,16,'E']['owner'] == '#180'
    assert {k for k,r in rows.items() if r['owner'] == '#178' and r['claim'] == 'discrepancy'} == {
        (59,16,'S'), (52,22,'E'), (53,22,'E'), (53,22,'W')}
if full:
    assert pair_counts == {'internal':1904,'adjacent':128,'limit':16}
    assert sum(r['current'] != r['candidate'] for r in rows.values()) == (34 if args.s134 else 68)
    assert sum(int(r['exception']) for r in rows.values()) == (237 if args.s134 else 245)
    totals = Counter(r['claim'] for r in [*previous_band.values(), *rows.values()])
    totals['image unresolved'] += len(prior - rows.keys() - previous_band.keys())
    assert sum(totals.values()) == len(union)
    print(pair_counts, totals, 'placeholders',len(history)-len(union))
