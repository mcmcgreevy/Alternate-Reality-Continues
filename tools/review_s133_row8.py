"""S133 refinement only. Classify row 8, screen later rows without credit."""
import csv
from collections import Counter
from check_s137 import raster
from review_s137 import (DOC, ledger, comparison, directions, codes, opposite, digest,
                         patterns, runtime, services, owners, read, key)

pixels = raster()
# No code 29 destination in this band is the implemented Tail of the Dog.
runtime_labels = {**runtime, 29: 'tavern code, no active entry', 37: 'blocked structure',
                  38: 'Arena refusal'}


def sample(x, y, direction):
    left = 16 * (x + (direction == 'E'))
    top = 16 * (y + (direction == 'S'))
    colors = []
    for t in range(3, 13):
        for n in (-1, 0, 1):
            u, v = (left+n, top+t) if direction in 'EW' else (left+t, top+n)
            rgba = pixels[v][u*4:u*4+4] if 0 <= u < 1024 else None
            colors.append((rgba[3:] + rgba[:3]).hex().upper() if rgba else 'outside')
    return f'{left},{top}', colors


def screen(y):
    for x in range(64):
        for d in directions:
            k = x, y, d
            a, b = codes(k)
            c, e = codes(opposite(*k))
            yield k, not (a == b == c == e and b in (0, 13))


# Eight signatures absent from S137. Each was inspected as ten three-pixel
# cross sections. A line or mark does not establish an interaction.
images = dict(patterns, **{
    '28da7b0a5e': 'centered door mark', '536a805dae': 'centered door mark',
    '39d82ddd70': 'offset door mark', '5fd3129d1a': 'offset door mark',
    '6b4aed8416': 'partial pale line', 'c86f27a150': 'continuous grey stripe',
    '81fda55892': 'grid or fill without pale line', 'e1848bff3c': 'continuous pale line'})


def assess(k, image):
    back = opposite(*k)
    a, b = codes(k)
    c, e = codes(back)
    if c is None:
        assert image == 'clipped'
        return ('outside supported interpretation', 'missing exterior pixels', 'no destination',
                'retain map bounds', '#12')
    if a == b == c == e and a in (0, 13):
        assert image == ('continuous pale line' if a else 'grid or fill without pale line')
        return ('verified match', 'visible divider only, traversal untested',
                'wall' if a else 'street continuity', 'compare source-facing view', '#146')
    for side in (k, back):
        if side in services:
            entry = services[side]
            cell = entry['destination_x'] + ',' + entry['destination_y']
            return ('image unresolved', 'door symbol cannot establish service',
                    entry['service'] + (' entry' if side == k else ' return'),
                    'trace marker ' + entry['marker'] + ' at ' + cell, owners[cell])
    if b == 14:
        return ('image unresolved', 'strip cannot identify side-specific artwork',
                'blocked in both encodings', 'compare colonnade and wall views', '#146')
    if 38 in (a, c):
        story = 'S127' if k[0] >= 24 else 'S128'
        return ('discrepancy' if a == 38 else 'image unresolved',
                'shared strip cannot establish entry', 'retained exterior refusal' if a == 38 else 'reverse fixture',
                'preserve ' + story + ' decision and retest before access changes', '#111')
    if k[0] in (6, 7, 8, 9):
        return ('discrepancy' if a != b else 'image unresolved',
                'shared mark cannot establish direction', 'Arena inner access',
                'check both faces against S128 before any route change', '#111')
    if a != c:
        return ('image unresolved', 'mark cannot prove asymmetric interaction',
                runtime[a] + ' vs ' + runtime[c], 'trace each direction independently', '#12')
    assert image == 'centered door mark' and a == b == c == e and a in (3, 5)
    return ('image unresolved', 'same symbol for ordinary and concealed doors',
            'examination and visibility', 'compare pre-examination views', '#146')


def review_row(y, image_labels, classify, *, movement_labels=runtime_labels):
    rows = []
    for k, special in screen(y):
        x, y, d = k
        back = opposite(*k)
        a, b = codes(k)
        c, e = codes(back)
        boundary, colors = sample(*k)
        if c is not None:
            assert sample(*back) == (boundary, colors)
        signature = digest(colors)
        image = image_labels[signature]
        claim, limit, impact, follow, owner = classify(k, image)
        assert a == int(ledger[k]['raw_edge']) == int(comparison[k]['current_raw_edge'])
        rows.append(dict(x=x, y=y, direction=d, historical=ledger[k]['raw_edge'],
                         prior=ledger[k]['audit_status'], current=a, candidate=b,
                         reverse_current=c, reverse_candidate=e, boundary=boundary,
                         strip_hash=signature, image=image, runtime=movement_labels[a],
                         exception=int(special), claim=claim, limitation=limit, impact=impact,
                         next=follow, owner=owner))
    return rows


def write_rows(name, rows):
    with (DOC / name).open('w', newline='', encoding='utf8') as stream:
        writer = csv.DictWriter(stream, fieldnames=rows[0], lineterminator='\n')
        writer.writeheader()
        writer.writerows(rows)


def main():
    rows = review_row(8, images, assess)
    write_rows('S133_ROW8.csv', rows)
    prior = {k for k in ledger if ledger[k]['audit_status'] == 'not_resolved_by_image'}
    existing = prior | {key(r) for r in read('S137_FACES.csv')}
    union = existing | {key(r) for r in rows}
    print(Counter(r['claim'] for r in rows), len(union), len(ledger) - len(union))
    for y in range(8, 16):
        print(y, sum(v for k,v in screen(y)), sum(codes(k)[0] != codes(k)[1] for k,v in screen(y)),
              sum(k in prior for k,v in screen(y)))


if __name__ == '__main__':
    main()
