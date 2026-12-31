"""Generate the S133 evidence overlay. The reviewed pilot must still agree."""
from collections import Counter
from review_s133_row8 import (assess, codes, images, opposite, owners, read,
                              review_row, runtime, services, write_rows)

# New strip signatures inspected on the remaining seven rows. One or two
# columns of pink do not tell us which side is usable.
labels = {**images,
          'ae6c3ea915': 'partial pale line', 'bcc21f3dbe': 'partial pale line',
          '8c5b1d50ac': 'grey stripe beside grid', '24b001cc13': 'centered door mark',
          **dict.fromkeys(('19ff823edd', 'fc6eaff2d8', 'fe3eed11c0',
                           'c905855a17', '3fff0df515'), 'offset door mark')}


def classify(k, image):
    back = opposite(*k)
    a, b = codes(k)
    c, e = codes(back)
    # Reuse the pilot only for the exact pilot keys or common cases.
    if (k[1] == 8 or c is None or (a == b == c == e and a in (0, 13))
            or k in services or back in services):
        return assess(k, image)
    if (26, 9, 'E') in (k, back):
        return ('discrepancy' if a == 5 else 'image unresolved',
                'offset mark shared by candidate 6 and 14',
                'concealed approach' if a == 5 else 'blocked reverse',
                'trace both directions under S131 and compare artwork under #146', '#180')
    if (16, 12) in (k[:2], back[:2]):
        return ('discrepancy' if a != b and k != (16, 12, 'S') else 'image unresolved',
                'shared mark cannot establish scenario dispatch',
                'exterior refusal' if a == 38 else 'inner door, no exterior access granted',
                'retain S128 and replay both directions before changing reachability', '#111')
    if 37 in (a,c) or 14 in (b,e):
        if a != c and min(a,c) < 7:
            return ('image unresolved', 'one strip spans a wall and a passable side',
                    runtime[a] + ' vs ' + runtime[c],
                    'trace directional access under #12 and compare artwork under #146', '#12')
        return ('image unresolved', 'image cannot separate structural variants',
                'blocked on both sides', 'compare source and reverse first-person views', '#146')
    assert a == b and c == e
    for side in (k, back):
        owner = owners.get('%d,%d' % side[:2])
        if owner in ('#118', '#125', '#111'):
            return ('image unresolved', 'mark cannot prove access to a duplicate or scenario',
                    runtime[a] + ' facing ' + runtime[c],
                    'verify reachability and dispatch from each side before inferring access', owner)
    if a != c:
        return ('image unresolved', 'mark cannot prove asymmetric interaction',
                runtime[a] + ' vs ' + runtime[c], 'trace both source directions separately', '#12')
    assert a in (3,5) and image == 'centered door mark'
    return ('image unresolved', 'same symbol for ordinary and concealed doors',
            'examination and visibility', 'compare pre-examination views', '#146')


if __name__ == '__main__':
    band = []
    for y in range(8,16):
        rows = review_row(y, labels, classify)
        if y == 8:
            normalized = [{k: '' if v is None else str(v) for k,v in row.items()} for row in rows]
            assert normalized == read('S133_ROW8.csv')
        print(y, Counter(r['claim'] for r in rows))
        band.extend(rows)
    print(Counter(r['image'] for r in band))
    print(Counter(r['owner'] for r in band if r['exception']))
    write_rows('S133_FACES.csv', band)
