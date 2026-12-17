"""Executable S140 contract, independent of game code and historical emulation."""
import csv
from pathlib import Path
from copy import deepcopy

HOUR = 3_600_000_000
TICK = HOUR // 4
LIMIT = 9_000_000_000_000_000
with (Path(__file__).resolve().parents[1] / 'docs/S140_canonical.csv').open() as source:
    rooms = list(csv.DictReader(source))


def stay(original, room, hours, draws, available=True, confirmed=True, abort_at=None):
    if not available or not confirmed or type(hours) is not int or not 1 <= hours <= 12:
        return original
    price = int(room['base']) * int(room['factor'].split()[0]) // 100
    if original['money'] < price or original['time'] + hours * HOUR > LIMIT:
        return original
    s = deepcopy(original)
    s['money'] -= price
    s['asleep'] = True
    for elapsed in range(1, hours + 1):
        for _ in range(4):
            s['time'] += s['phase']
            if s['digestion'] < 128:
                s['hunger'] += 64
            s['thirst'] += 64 + 20 * s['hot']
            s['digestion'] = max(0, s['digestion'] - 3)
            s['phase'] = TICK
        s['time'] = original['time'] + elapsed * HOUR
        s['phase'] = original['phase']
        if elapsed == abort_at:
            return original
        rested = draws[s['cursor']] < int(room['rest_out_of_256'])
        s['cursor'] += 1
        s['fatigue'] = max(0, s['fatigue'] - (7 if rested else 1))
        if rested:
            s['hp'] += max(0, min(6, s['max_hp'] - s['hp']))
    s['asleep'] = False
    return s


def check():
    start = dict(time=23*HOUR+HOUR//2, phase=TICK//2, money=20, cursor=0,
                 hp=10, max_hp=30, fatigue=20, hunger=0, thirst=0, hot=False,
                 digestion=0, asleep=False)
    bed = rooms[1]
    original = deepcopy(start)
    # Exercise the approved tariffs independently of candidate price differences.
    for index, charge in [(11, 40), (50, 7), (52, 22)]:
        guest = dict(start, money=charge)
        assert stay(guest, rooms[index], 1, [255])['money'] == 0
        short = dict(guest, money=charge - 1)
        assert stay(short, rooms[index], 1, []) is short
    assert len(rooms) == 70 and bed['inn'] == 'Green Boar Inn'
    for hours in (1,12):
        result = stay(start, bed, hours, [255]*hours)
        assert result['money'] == 0 and result['cursor'] == hours
        assert result['hunger'] == result['thirst'] == hours*256
        assert result['phase'] == start['phase'] and not result['asleep']
    mixed = stay(start, bed, 2, [45,44])
    assert (mixed['fatigue'], mixed['hp'], mixed['time']) == (12,16,25*HOUR+HOUR//2)
    for hours in (0,13,1.5):
        assert stay(start, bed, hours, []) == original
    for kw in (dict(confirmed=False),dict(available=False),dict(abort_at=2)):
        assert stay(start, bed, 2, [44], **kw) == original
    for state in (dict(start,money=19),dict(start,time=LIMIT-HOUR+1)):
        assert stay(state, bed, 1, []) is state
    capped = stay(dict(start, time=LIMIT-HOUR, hp=29, fatigue=2, digestion=130, hot=True), bed, 1, [0])
    assert (capped['hp'], capped['fatigue'], capped['time']) == (30,0,LIMIT)
    assert (capped['hunger'], capped['thirst']) == (192,336)
    assert stay(dict(start,hp=31),bed,1,[0])['hp'] == 31
    assert start == original
    print('S140 transaction fixtures passed')


if __name__ == '__main__':
    check()
