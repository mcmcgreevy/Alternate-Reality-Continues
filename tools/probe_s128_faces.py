"""Check the 14 S128 holds against the candidate map and movement routines."""
from preflight_sprint8 import DIRECTIONS, STEPS, ledger
from probe_s108_st_passage import run_face
from probe_s127_arrival import CITY, check

KEYS = ("16,1S 16,2N 16,2S 5,7E 6,7E 6,7W 5,8E 6,8E 6,8W "
        "16,12N 16,12E 16,12S 16,12W 16,13N").split()


def cell(x, y):
    offset = 0x34a4 + 4 * (64 * y + x)
    return CITY[offset:offset+4]


def nibble(data, direction):
    return (int.from_bytes(data[:2], 'big') >> (8, 12, 0, 4)[direction]) & 15


def main():
    holds = ledger('review-dispositions')
    comparison = ledger('candidate-st-face-comparison')
    blocked, requests = set(), set()
    assert len(set(KEYS)) == len(KEYS) == 14
    for key in KEYS:
        x, y = map(int, key[:-1].split(','))
        direction = DIRECTIONS.index(key[-1])
        dx, dy = STEPS[direction]
        target = x + dx, y + dy
        row = holds[x, y, direction]
        face = nibble(cell(x, y), direction)
        opposite = (direction + 2) % 4
        reverse = nibble(cell(*target), opposite)
        marker, category = cell(*target)[2:]
        assert int(row['candidate_value']) == face
        assert int(comparison[target + (opposite,)]['candidate_nibble']) == reverse
        assert int(row['current_raw_edge']) == (38 if marker == 51 else 3)
        assert row['disposition'] == ('hold_original_access_evidence' if marker == 51 or face == 14
                                      else 'hold_directional_and_interaction_semantics')
        assert run_face(CITY, face)['crossed'] == (face == 4)
        if face == 14:
            blocked.add(key)
        elif category == 6:
            requests.add(key)
            for heading, command in ((direction, 1), (opposite, 2)):
                for slot in (0, 9):
                    check(x, heading, command, 60, slot, y=y, destination=target)
        else:
            assert category == 0
        print(key, face, reverse, marker, category, row['evidence_document'])
    assert blocked == {'6,7E', '16,12E', '16,12W'}
    assert requests == {'16,2S', '6,8E', '16,12N'}


if __name__ == '__main__':
    main()
