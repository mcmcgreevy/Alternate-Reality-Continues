"""S130 candidate movement and gate isolation. No physical media writes."""
from collections import Counter
from hashlib import sha256
from check_s137 import raster
from preflight_sprint8 import DIRECTIONS, STEPS, ledger
from probe_s108_st_passage import run_face
from probe_s127_arrival import CITY, check
from probe_s128_faces import cell, nibble

# Each gate has two lateral approaches and a separate City-facing approach.
# Only the southern City-facing reverse is itself a held key.
GATES = {
    (35,0): (0x4a46, ((34,0,'E'), (36,0,'W'), (35,1,'N'))),
    (0,36): (0x4b46, ((0,35,'S'), (0,37,'N'), (1,36,'W'))),
    (35,63): (0x4906, ((34,63,'E'), (36,63,'W'), (35,62,'S'))),
}


def strip(pixels, x, y, facing):
    left, top = 16*(x+(facing == 1)), 16*(y+(facing == 2))
    colors = []
    for along in range(3,13):
        for offset in (-1,0,1):
            dx,dy = (offset,along) if facing % 2 else (along,offset)
            u,v = left+dx, top+dy
            assert 0 <= u < 1024 and 0 <= v < 1024
            rgba = pixels[v][4*u:4*u+4]
            colors.append((rgba[3:]+rgba[:3]).hex().upper())
    return left, top, sha256('.'.join(colors).encode()).hexdigest()[:10], colors.count('FFB07070')


def main():
    pixels = raster(1024)
    holds = ledger('review-dispositions')
    review = ledger('passable-face-review')
    current = ledger('current-city-faces')
    comparison = ledger('candidate-st-face-comparison')
    identified = Counter()
    for y in range(64):
        for x in range(64):
            data = cell(x,y)
            if data[2] in (73,74,75):
                category = data[3] & 31
                identified[data[2],category] += 1
                assert category == (6 if (x,y) in GATES else 0)
    print('Marker/category occurrences', identified)
    seen = set()
    for gate,(gate_word, approaches) in GATES.items():
        assert int.from_bytes(cell(*gate)[2:], 'big') == gate_word
        for x,y,bearing in approaches:
            face = DIRECTIONS.index(bearing)
            dx,dy = STEPS[face]
            assert gate == (x+dx,y+dy)
            reverse = (face+2)%4
            street_word = int.from_bytes(cell(x,y)[2:], 'big')
            lateral = street_word == 0x5f20
            assert lateral or street_word == ((gate_word & 0xff00) | 0x40)
            southern_exit = gate == (35,63) and not lateral
            evidence = strip(pixels,x,y,face)
            assert evidence == strip(pixels,*gate,reverse)
            print((x,y,bearing),gate,evidence)
            directions = [((x,y),gate,face,street_word,gate_word,0 if lateral else 3,3),
                          (gate,(x,y),reverse,gate_word,street_word,13 if lateral else 3,
                           13 if lateral else 0 if southern_exit else 3)]
            for start,end,d,source,target,raw,candidate in directions:
                key = (*start,d)
                assert int(current[key]['raw_edge']) == raw
                assert int(comparison[key]['candidate_nibble']) == nibble(cell(*start),d) == candidate
                assert run_face(CITY,candidate)['crossed'] == (candidate < 7)
                if raw != candidate:
                    assert key not in seen
                    seen.add(key)
                    hold, row = holds[key], review[key]
                    assert hold['disposition'] == 'hold_directional_and_interaction_semantics'
                    assert hold['evidence_document'] == 'S05_PASSABLE_FACE_REVIEW.md'
                    assert (int(hold['current_raw_edge']),int(hold['candidate_value'])) == (raw,candidate)
                    assert (int(row['destination_x']),int(row['destination_y'])) == end
                    assert (int(row['destination_marker']),int(row['destination_type'])) == (target>>8,target&31)
                    reverse_values = int(row['reverse_current_edge']),int(row['reverse_candidate_edge'])
                    assert reverse_values == ((13,13) if lateral else (3,3))
                for slot in (*range(8),9):
                    for heading,command in ((d,1),((d+2)%4,2)):
                        check(start[0],heading,command,60,slot,y=start[1],destination=end,
                              source_cell=source,target_cell=target,blocked=candidate>=7,
                              street_input=(source & 31) == 0)
    assert {f'{x},{y}{DIRECTIONS[d]}' for x,y,d in seen} == set(
        '34,0E 36,0W 0,35S 0,37N 34,63E 36,63W 35,63N'.split())
    print('7 holds, 18 local faces, 162 entry and 162 injected reverse cases passed')


if __name__ == '__main__':
    main()
