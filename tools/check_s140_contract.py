"""Executable S140 contract, independent of game code and historical emulation."""
import csv
import json
from decimal import Decimal
from pathlib import Path
from copy import deepcopy

HOUR = 3_600_000_000
TICK = HOUR // 4
LIMIT = 9_000_000_000_000_000
with (Path(__file__).resolve().parents[1] / 'docs/S140_canonical.csv').open() as source:
    rooms = list(csv.DictReader(source))


def checkpoint(state):
    return None if state['asleep'] else json.dumps(state, sort_keys=True)


def tick(s, draw):
    paused = s['digestion'] >= 128
    rate = 64 if s['asleep'] else 128
    if not paused:
        s['hunger'] = min(65280, s['hunger'] + rate)
    s['thirst'] = min(65280, s['thirst'] + rate + 20 * s['hot'])
    s['digestion'] = max(0, s['digestion'] - 3)
    # Only the normal, unburdened awake comparison uses this accrual counter.
    if not s['asleep']:
        s['accrued_raw'] += 128
    for need, severe in [('hunger', 97), ('thirst', 57)]:
        if (need == 'hunger' and paused) or s[need] < severe * 256:
            continue
        if draw(need) >= 128:
            while draw(need + '_target') & 7 == 7:
                pass


def stay(original, room, hours, draws, available=True, confirmed=True, abort_at=None,
         trace=None, partitions=()):
    if room not in rooms or not available or not confirmed or type(hours) is not int or not 1 <= hours <= 12:
        return original
    price = int(room['base']) * int(room['factor'].split()[0]) // 100
    if original['money'] < price or original['time'] + hours * HOUR > LIMIT:
        return original
    s = deepcopy(original)
    s['money'] -= price
    s['asleep'] = True
    events = []

    def draw(owner):
        value = draws[s['cursor']]
        events.append((s['time'], owner, value))
        s['cursor'] += 1
        return value

    # Deadlines are relative to booking. A partition cannot restart either clock.
    elapsed = 0
    recovery = HOUR
    for end in (*partitions, hours * HOUR):
        assert elapsed <= end <= hours * HOUR
        while elapsed < end:
            step = min(end - elapsed, s['phase'], recovery - elapsed)
            elapsed += step
            s['time'] += step
            s['phase'] -= step
            if s.get('effect_due') == s['time']:
                s['effect_due'] = None
                events.append((s['time'], 'effect'))
            if not s['phase']:
                events.append((s['time'], 'tick'))
                tick(s, draw)
                s['phase'] = TICK
            if elapsed == recovery:
                assert checkpoint(s) is None
                rested = draw('rest') < int(room['rest_out_of_256'])
                reduction = 7 if rested else 1
                s['fatigue'] = max(0, s['fatigue'] - reduction)
                if rested:
                    s['hp'] += max(0, min(6, s['max_hp'] - s['hp']))
                events.append((s['time'], 'recovery', elapsed // HOUR, rested,
                               reduction, s['fatigue'], s['hp']))
                if elapsed // HOUR == abort_at:
                    return original
                recovery += HOUR
    s['asleep'] = False
    if trace is not None:
        trace.extend(events + [(s['time'], 'wake')])
    return s


def check():
    start = dict(time=23*HOUR+HOUR//2, phase=TICK//2, money=20, cursor=0,
                 hp=10, max_hp=30, fatigue=20, hunger=0, thirst=0, hot=False,
                 digestion=0, asleep=False, accrued_raw=0)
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
    for kw in (dict(confirmed=False),dict(available=False),dict(abort_at=1),dict(abort_at=2)):
        pending = []
        assert stay(start, bed, 2, [44,44], trace=pending, **kw) == original
        assert not pending
    for state in (dict(start,money=19),dict(start,time=LIMIT-HOUR+1)):
        assert stay(state, bed, 1, []) is state
    capped = stay(dict(start, time=LIMIT-HOUR, hp=29, fatigue=2, digestion=130, hot=True), bed, 1, [0])
    assert (capped['hp'], capped['fatigue'], capped['time']) == (30,0,LIMIT)
    assert (capped['hunger'], capped['thirst']) == (192,336)
    assert stay(dict(start,hp=31),bed,1,[0])['hp'] == 31
    assert stay(start, None, 1, []) == original
    verify_matrix(start)
    verify_timeline(start, bed, mixed)
    assert start == original
    print('S140 transaction fixtures passed')


def verify_matrix(start):
    # Independent transcription of Kroah lines 120-129 and 142-148.
    factors = {"Green Boar Inn": 100, "Lazy Griffin Inn": 200, "Sleeping Dragon Inn": 50,
               "Traveller's Inn": 600, "Midnight Inn": 300, "Warrior's Retreat": 75,
               "Royal Resort Inn": 800}
    prices = [10,20,30,40,50,100,200,400,800,1600]
    thresholds = [30,45,60,85,100,140,170,200,240,255]
    assert len({r['room'] for r in rooms}) == 10
    for index, room in enumerate(rooms):
        marker, tier = divmod(index, 10)
        inn = list(factors)[marker]
        exact = Decimal(prices[tier]) * factors[inn] / 100
        assert room['inn'] == inn and room['room'] == rooms[tier]['room']
        assert int(room['base']) == prices[tier] and room['factor'] == f'{factors[inn]} %'
        assert Decimal(room['exact_coppers']) == exact
        assert int(room['rest_out_of_256']) == thresholds[tier]
        for hours in (1, 12):
            assert stay(dict(start, money=int(exact)), room, hours, [255]*hours)['money'] == 0
            short = dict(start, money=int(exact)-1)
            assert stay(short, room, hours, []) == short
        if marker == 0:
            for byte in range(256):
                result = stay(start | {'money': 1600}, room, 1, [byte])
                expected = (13,16) if byte < thresholds[tier] else (19,10)
                assert (result['fatigue'], result['hp']) == expected and result['cursor'] == 1


def verify_timeline(start, bed, mixed):
    trace = []
    restored = json.loads(checkpoint(start))
    assert stay(restored, bed, 2, [45,44], trace=trace,
                partitions=(1, TICK//2, HOUR-1, HOUR, HOUR, HOUR+1)) == mixed
    first = start['time'] + HOUR
    assert [event for event in trace if event[1] == 'recovery'] == [
        (first, 'recovery', 1, False, 1, 19, 10),
        (first+HOUR, 'recovery', 2, True, 7, 12, 16)]
    assert [e[0] for e in trace if e[1] == 'tick'] == [
        start['time'] + TICK//2 + n*TICK for n in range(8)]
    awake = json.loads(checkpoint(mixed))
    assert awake == mixed and awake['accrued_raw'] == 0
    tick(awake, None)
    assert (awake['hunger'], awake['thirst'], awake['accrued_raw'], awake['cursor']) == (640,640,128,2)
    # Both needs first reach severe at the very last tick. Reject target seven.
    guest = dict(start, phase=TICK, effect_due=first, hunger=96*256, thirst=56*256)
    stream = [128,7,3,0,44]
    trace = []
    result = stay(guest, bed, 1, stream, trace=trace)
    assert [e[1] for e in trace if e[0] == first] == [
        'effect','tick','hunger','hunger_target','hunger_target','thirst','rest','recovery','wake']
    assert result['cursor'] == 5 and result['hp'] == 16
    before = checkpoint(guest)
    assert checkpoint(stay(guest, bed, 1, stream, abort_at=1)) == before == checkpoint(guest)
    capped = dict(start, fatigue=0, hp=30, hunger=65280, thirst=65280, digestion=130)
    result = stay(capped, bed, 1, [0]*8)
    assert result['cursor'] == 8 and result['hunger'] == result['thirst'] == 65280
    assert result['fatigue'] == 0 and result['hp'] == 30


if __name__ == '__main__':
    check()
