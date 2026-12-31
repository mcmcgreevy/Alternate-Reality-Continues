"""Generate the S134 overlay without modifying the S05 source ledgers."""
from collections import Counter
from review_s133 import labels
from review_s133_row8 import (assess, codes, opposite, owners, review_row,
                              runtime_labels, services, write_rows)

# Five additional 30-pixel strips. Pink occupies one or two columns on the
# offset marks. A single pale column beside grey fill is not a complete wall.
images = {**labels, '061ed92191': 'offset door mark', 'dca0443ca7': 'offset door mark',
          '7d10b0b6f7': 'offset door mark', '77b38beb14': 'partial pale line',
          '95bdf2a985': 'partial pale line'}
movement = {**runtime_labels, 38: 'blocked gate approach'}
passages = {
    (17,16,'E'): ('#180', 'concealed approach', 'check opening and return at marker 56 with #123'),
    (59,16,'S'): ('#178', 'Palace approach blocked', 'trace marker 47 type 6 and restore with #112'),
    (52,22,'E'): ('#178', 'gate approach blocked', 'check marker 48 type 0 separately with #113'),
    (53,22,'E'): ('#178', 'east gate exit', 'trace east exit and reverse independently with #113'),
    (53,22,'W'): ('#178', 'west gate exit', 'trace west exit toward the blocked approach with #113'),
}


def classify(k, image):
    back = opposite(*k)
    a, b = codes(k)
    c, e = codes(back)
    if c is None or (a == b == c == e and a in (0,13)) or k in services or back in services:
        return assess(k, image)
    # Both directions may have their own passage owner. Prefer the source.
    for side in (k, back):
        if side in passages:
            owner, impact, follow = passages[side]
            return ('discrepancy' if side == k else 'image unresolved',
                    'shared mark cannot prove directional interaction',
                    impact if side == k else 'reverse of ' + impact, follow, owner)
    if 14 in (b,e):
        assert min(a,c) >= 13
        return ('image unresolved', 'strip cannot identify side-specific structure',
                'blocked on both sides', 'compare wall and colonnade views from both sides', '#146')
    assert a == b and c == e
    for side in (k, back):
        owner = owners.get('%d,%d' % side[:2])
        if owner:
            return ('image unresolved', 'symbol cannot establish location access',
                    movement[a] + ' opposite ' + movement[c],
                    'check source reachability and destination dispatch before inferring access', owner)
    if a != c:
        return ('image unresolved', 'shared strip cannot settle asymmetric movement',
                movement[a] + ' opposite ' + movement[c],
                'trace each source direction separately and route artwork to #146', '#12')
    assert image == 'centered door mark' and a in (3,5)
    return ('image unresolved', 'same symbol for ordinary and concealed doors',
            'examination and visibility', 'compare source views before examination', '#146')


if __name__ == '__main__':
    band = []
    for y in range(16,24):
        rows = review_row(y, images, classify, movement_labels=movement)
        print(y, Counter(r['claim'] for r in rows))
        band.extend(rows)
    print(Counter(r['image'] for r in band))
    print(Counter(r['owner'] for r in band if r['exception']))
    write_rows('S134_FACES.csv', band)
