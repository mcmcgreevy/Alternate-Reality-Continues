"""Verify the four S131 holds and independently replay both source faces."""
from collections import deque
from preflight_sprint8 import DIRECTIONS, STEPS, ledger
from probe_s127_arrival import CITY, check
from probe_s128_faces import cell, nibble
from probe_s108_st_passage import run_face
from review_s133_row8 import sample, digest, codes

# Current and candidate outward, current and candidate back, source and
# destination marker/category bytes (including high flags).
CASES = {
    (27,7,'W'): (5,6,13,14,0x5540,0x5100),
    (26,9,'E'): (5,6,13,14,0x5140,0x5540),
    (17,16,'E'): (5,6,5,5,0x4600,0x3808),
    (34,46,'W'): (5,13,13,13,0x4800,0x5940),
}


def route_screen(close_west):
    # Same optimistic City routing as the guide, excluding the modal tavern.
    # Only override this one directed edge in memory.
    queue = deque([(35,36)])
    distance = {(35,36):0}
    while queue:
        x,y = queue.popleft()
        for bearing,(dx,dy) in zip(DIRECTIONS,STEPS):
            target = x+dx,y+dy
            if target in distance or target in ((39,33),(39,34)):
                continue
            if not all(0 <= n < 64 for n in target):
                continue
            if close_west and (x,y,bearing) == (34,46,'W'):
                continue
            if codes((x,y,bearing))[0] in range(8):
                distance[target] = distance[x,y]+1
                queue.append(target)
    return distance


def main():
    holds = ledger('review-dispositions')
    current = ledger('current-city-faces')
    comparison = ledger('candidate-st-face-comparison')
    for (x,y,bearing), expected in CASES.items():
        direction = DIRECTIONS.index(bearing)
        dx,dy = STEPS[direction]
        target = x+dx, y+dy
        hold = holds[x,y,direction]
        wall = expected[1] == 13
        assert hold['disposition'] == ('hold_original_access_evidence' if wall else 'hold_directional_and_interaction_semantics')
        assert int(hold['candidate_value']) == expected[1]
        assert int(hold['current_raw_edge']) == expected[0]
        boundary, colors = sample(x,y,bearing)
        print(x,y,bearing,hold['evidence_document'],boundary,digest(colors),
              colors.count('FFD0D0B0'),colors.count('FFB07070'))
        for start,end,facing,index in [((x,y),target,direction,0), (target,(x,y),(direction+2)%4,2)]:
            key = (*start,facing)
            face = nibble(cell(*start),facing)
            assert int(current[key]['raw_edge']) == expected[index]
            assert codes((*start,DIRECTIONS[facing])) == expected[index:index+2]
            assert face == int(comparison[key]['candidate_nibble']) == expected[index+1]
            assert sample(*start,DIRECTIONS[facing]) == (boundary,colors)
            source = int.from_bytes(cell(*start)[2:], 'big')
            dest = int.from_bytes(cell(*end)[2:], 'big')
            assert (source,dest) == (expected[4:] if index == 0 else expected[4:][::-1])
            assert run_face(CITY,face)['crossed'] == (face < 7)
            for heading,command in ((facing,1),((facing+2)%4,2)):
                for speed in (6,60,108):
                    check(start[0],heading,command,speed,0,y=start[1],destination=end,
                          source_cell=source,target_cell=dest,blocked=face>=7,
                          street_input=(source & 31) == 0)
    print('Four holds, eight local face checks and 48 movement replays passed')
    original, closed = route_screen(False), route_screen(True)
    print('reachable',len(original),len(closed),'lost',sorted(original.keys()-closed.keys())[:12],
          'changed distances',sum(original[k] != closed[k] for k in closed),
          '33,46',original[33,46],closed.get((33,46)))


if __name__ == '__main__':
    main()
