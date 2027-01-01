"""Research only. Source-directed City movement, isolated from real media."""
import csv
from collections import deque
from preflight_sprint8 import DIRECTIONS, STEPS, ROOT, ledger
from probe_s128_faces import cell, nibble
from probe_s127_arrival import CITY, check
from probe_s108_st_passage import run_face

# Keys are original holds, not inferred reverse obligations.
CASES = {
    (59,16,'S'): (37,6,13,13,0x4400,0x2f06),
    (52,22,'E'): (38,4,3,4,0x4500,0x3000),
    (53,22,'E'): (3,4,3,3,0x3000,0x2f06),
    (53,22,'W'): (3,4,38,4,0x3000,0x4500),
}


def marker_type(position):
    return int.from_bytes(cell(*position)[2:], 'big')


def screen():
    # Geometry screen only. Allow all low faces but stop before leaving type 0.
    queue = deque([(35,36)])
    seen = set(queue)
    approaches = set()
    while queue:
        x,y = queue.popleft()
        for direction,(dx,dy) in enumerate(STEPS):
            target = x+dx,y+dy
            if not all(0 <= coordinate < 64 for coordinate in target):
                continue
            if nibble(cell(x,y), direction) >= 7:
                continue
            if marker_type(target) in (0x2f06,0x3006):
                approaches.add((x,y,DIRECTIONS[direction],target))
            elif (marker_type(target) & 31) == 0 and target not in seen:
                queue.append(target)
                seen.add(target)
    print('Candidate City-only screen', len(seen), sorted(approaches))
    assert (53,22) in seen and (61,21) not in seen
    assert approaches == {(53,22,'E',(54,22)), (59,16,'S',(59,17))}


def main():
    holds = ledger('review-dispositions')
    with (ROOT/'docs/S134_FACES.csv').open(encoding='utf-8-sig') as source:
        rows = [r for r in csv.DictReader(source) if r['owner'] == '#178' and r['claim'] == 'discrepancy']
    assert len(rows) == len(CASES)
    assert {(int(r['x']),int(r['y']),r['direction']) for r in rows} == set(CASES)
    for (x,y,bearing), expected in CASES.items():
        direction = DIRECTIONS.index(bearing)
        reverse = (direction + 2) % 4
        dx,dy = STEPS[direction]
        target = x+dx,y+dy
        hold = holds[x,y,direction]
        back = ledger_current(*target,reverse)
        forward = nibble(cell(x,y),direction)
        other = nibble(cell(*target),reverse)
        assert (int(hold['current_raw_edge']),forward,back,other,marker_type((x,y)),marker_type(target)) == expected
        assert int(hold['candidate_value']) == forward
        assert ledger_current(x,y,direction) == expected[0]
        assert hold['disposition'] == ('hold_original_access_evidence' if x != 53 else 'hold_directional_and_interaction_semantics')
        assert run_face(CITY, forward)['crossed']
        assert run_face(CITY, other)['crossed'] == (other < 7)
        for slot in (*range(8),9):
            for heading, command in ((direction,1),(reverse,2)):
                check(x,heading,command,60,slot,y=y,destination=target,
                      source_cell=expected[4],target_cell=expected[5])
        print(x,y,bearing,hold['evidence_document'], '18 cases', 'Palace 0501' if expected[5] == 0x2f06 else 'City update')
    for heading,command in ((0,1),(2,2)):
        check(59,heading,command,60,0,y=17,destination=(59,16),
              source_cell=0x2f06,target_cell=0x4400,blocked=True)
    assert marker_type((61,21)) == 0x3006
    screen()


current = ledger('current-city-faces')


def ledger_current(x,y,direction):
    return int(current[x,y,direction]['raw_edge'])


if __name__ == '__main__':
    main()
