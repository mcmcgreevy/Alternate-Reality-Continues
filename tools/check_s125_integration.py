"""Executable S125 research contract. Not imported by Godot or a production loader.

Legacy input is assumed to have passed the existing version-specific validator;
the Godot legacy audit separately tests that boundary. Injected bytes model draw
ordering, not the PCG algorithm (covered separately by the Godot RNG check).
"""
from copy import deepcopy
from fractions import Fraction
import json
import math
from pathlib import Path

from check_s124_contract import STAT_ORDER, INTERVAL_US, ByteDraws, penalty_attempt

MAX_RAW = 255 * 256
MAX_TIME = 9_000_000_000_000_000
SHADOWS = ('hunger', 'thirst', 'digestion', 'hunger_rate', 'thirst_rate')


def integer(value, low, high):
    return type(value) in (int, float) and math.isfinite(value) and value == int(value) and low <= value <= high


def stage(need, raw):
    boundaries = (17, 49, 97) if need == 'hunger' else (17, 33, 57)
    return sum(raw >= boundary * 256 for boundary in boundaries)


def fresh():
    return dict(version=1, hunger_raw=0, thirst_raw=0, digestion=0,
                hunger_penalties={name: 0 for name in STAT_ORDER},
                thirst_penalties={name: 0 for name in STAT_ORDER},
                bloating_speed_penalty=0, tick_remaining_game_microseconds=INTERVAL_US,
                rate_context=dict(asleep=False, hot=False))


def validate(payload):
    if not isinstance(payload, dict) or set(payload) != set(fresh()):
        raise ValueError('metabolism shape')
    if type(payload['version']) is not int or payload['version'] != 1:
        raise ValueError('metabolism version')
    for key, low, high in [('hunger_raw', 0, MAX_RAW), ('thirst_raw', 0, MAX_RAW),
                           ('digestion', 0, 255), ('tick_remaining_game_microseconds', 1, INTERVAL_US)]:
        if not integer(payload[key], low, high):
            raise ValueError(key)
    for source in ('hunger', 'thirst'):
        owned = payload[source + '_penalties']
        if not isinstance(owned, dict) or set(owned) != set(STAT_ORDER):
            raise ValueError('owned contributions')
        if any(not integer(value, 0, 255) for value in owned.values()):
            raise ValueError('contribution domain')
        if stage(source, payload[source + '_raw']) == 0 and any(owned.values()):
            raise ValueError('uncleared recovery')
    if not integer(payload['bloating_speed_penalty'], 0, 4) or payload['bloating_speed_penalty'] != (4 if payload['digestion'] >= 128 else 0):
        raise ValueError('inconsistent bloating')
    context = payload['rate_context']
    if not isinstance(context, dict) or set(context) != {'asleep', 'hot'} or any(type(x) is not bool for x in context.values()):
        raise ValueError('rate context')
    return deepcopy(payload)


def resolve(payload):
    for source in ('hunger', 'thirst'):
        if stage(source, payload[source + '_raw']) == 0:
            payload[source + '_penalties'] = {name: 0 for name in STAT_ORDER}
    payload['bloating_speed_penalty'] = 4 if payload['digestion'] >= 128 else 0


def migrate(validated_legacy):
    """Projection after existing validation/migrations, retaining other data exactly."""
    result = deepcopy(validated_legacy)
    version = result['version']
    if version not in range(3, 10) or 'metabolism' in result or 'metabolism_legacy' in result:
        raise ValueError('unsupported or downgraded envelope')
    payload = fresh()
    character = result['character']
    legacy = dict(version=1, source_save_version=version,
                  character_fields={key: deepcopy(character[key]) for key in SHADOWS if key in character},
                  extra_needs={key: deepcopy(value) for key, value in result['needs'].items() if key not in ('hunger', 'thirst')})
    for source in ('hunger', 'thirst'):
        # Version 3's prior migration already supplies neutral authoritative needs.
        payload[source + '_raw'] = (0 if version == 3 else result['needs'][source]) * 256
    digestion = character.get('digestion', 0)
    payload['digestion'] = min(255, math.floor(digestion))
    for key in SHADOWS:
        character.pop(key, None)
    resolve(payload)
    result.update(version=10, metabolism=validate(payload), metabolism_legacy=legacy,
                  needs={source: payload[source + '_raw'] / 256 for source in ('hunger', 'thirst')})
    return result


def restore_envelope(data):
    """S125-specific validation only; existing world/effect/RNG checks still required."""
    if type(data.get('version')) is not int or data['version'] != 10:
        raise ValueError('save version')
    payload = validate(data['metabolism'])
    views = data['needs']
    if not isinstance(views, dict) or set(views) != {'hunger', 'thirst'}:
        raise ValueError('need views')
    for source in ('hunger', 'thirst'):
        if type(views[source]) not in (int, float) or views[source] != payload[source + '_raw'] / 256:
            raise ValueError('need view mismatch')
    if any(key in data['character'] for key in SHADOWS):
        raise ValueError('active shadow')
    legacy = data['metabolism_legacy']
    if not isinstance(legacy, dict) or set(legacy) != {'version', 'source_save_version', 'character_fields', 'extra_needs'}:
        raise ValueError('legacy record shape')
    if type(legacy['version']) is not int or legacy['version'] != 1 or not integer(legacy['source_save_version'], 0, 9) or legacy['source_save_version'] in (1, 2):
        raise ValueError('legacy record version')
    if not isinstance(legacy['character_fields'], dict) or not set(legacy['character_fields']).issubset(SHADOWS):
        raise ValueError('legacy character shape')
    if any(type(v) not in (int, float) or not math.isfinite(v) or not 0 <= v <= 1_000_000 for v in legacy['character_fields'].values()):
        raise ValueError('legacy character domain')
    if not isinstance(legacy['extra_needs'], dict) or any(k in ('hunger', 'thirst') or not integer(v, 0, 100) for k, v in legacy['extra_needs'].items()):
        raise ValueError('legacy need domain')
    if legacy['source_save_version'] == 0 and (legacy['character_fields'] or legacy['extra_needs']):
        raise ValueError('new character legacy data')
    return deepcopy(data)


class Timeline:
    def __init__(self, payload, values):
        self.payload = validate(payload)
        self.bytes = ByteDraws(values)
        self.now = 0
        self.stock = {'food': 2, 'water': 2}
        self.bonus = 5
        self.other_penalty = 0
        self.base_speed = 13
        self.walking_units = Fraction(0)
        self.events = []
        self.log = []
        self.wallet = 100

    def purchase(self, item):
        if self.wallet < item['copper']:
            return False
        candidate = deepcopy(self)
        candidate._advance(candidate.now + item['minutes'] * 60_000_000)
        candidate.wallet -= item['copper']
        candidate.stock['food'] += item['food']
        candidate.stock['water'] += item['water']
        p = candidate.payload
        p['hunger_raw'] = max(0, p['hunger_raw'] - item['hunger'] * 256)
        p['thirst_raw'] = max(0, p['thirst_raw'] - item['thirst'] * 256)
        p['digestion'] = min(255, p['digestion'] + 2 * item['hunger'])
        resolve(p)
        self.__dict__ = candidate.__dict__
        return True

    def rate(self):
        p = self.payload
        effective = self.base_speed + self.bonus - self.other_penalty - p['hunger_penalties']['speed'] - p['thirst_penalties']['speed'] - p['bloating_speed_penalty']
        return min(36, max(0, int(Fraction(effective + 5, 6)) * 2))

    def consume(self, kind):
        if not self.stock[kind]:
            return False
        source, relief, added = ('hunger', 4096, 28) if kind == 'food' else ('thirst', 3840, 14)
        self.stock[kind] -= 1
        self.payload[source + '_raw'] = max(0, self.payload[source + '_raw'] - relief)
        self.payload['digestion'] = min(255, self.payload['digestion'] + added)
        resolve(self.payload)
        return True

    def advance(self, end):
        # A transaction copy also isolates consumed fixture bytes on late failure.
        candidate = deepcopy(self)
        candidate._advance(end)
        self.__dict__ = candidate.__dict__

    def _advance(self, end):
        if not integer(end, self.now, MAX_TIME):
            raise ValueError('time range')
        while self.now < end or any(event[0] == self.now for event in self.events):
            next_tick = self.now + self.payload['tick_remaining_game_microseconds']
            boundary = min([end, next_tick] + [event[0] for event in self.events])
            if boundary < self.now:
                raise ValueError('past event')
            elapsed = boundary - self.now
            self.walking_units += Fraction(elapsed * self.rate(), 15_000_000)
            self.payload['tick_remaining_game_microseconds'] -= elapsed
            self.now = boundary
            due = sorted((event for event in self.events if event[0] == boundary), key=lambda e: e[1])
            self.events = [event for event in self.events if event[0] != boundary]
            for _, _, kind in due:
                self.log.append((boundary, kind))
                if kind in ('food', 'water'):
                    self.consume(kind)
                elif kind == 'effect_expiry':
                    self.bonus = 0
                elif kind == 'external_draw':
                    self.bytes.draw()  # Ordering stand-in, not Godot next_facing.
                elif kind == 'fail':
                    raise ValueError('injected late failure')
                else:
                    raise ValueError('unknown command')
            if self.payload['tick_remaining_game_microseconds'] == 0:
                p = self.payload
                normal = 64 if p['rate_context']['asleep'] else 128
                p['hunger_raw'] = min(MAX_RAW, p['hunger_raw'] + normal)
                p['thirst_raw'] = min(MAX_RAW, p['thirst_raw'] + normal + (20 if p['rate_context']['hot'] else 0))
                p['digestion'] = max(0, p['digestion'] - 3)
                resolve(p)
                for source in ('hunger', 'thirst'):
                    if stage(source, p[source + '_raw']) == 3:
                        owned = [p[source + '_penalties'][stat] for stat in STAT_ORDER]
                        penalty_attempt(owned, self.bytes)
                        p[source + '_penalties'] = dict(zip(STAT_ORDER, owned))
                p['tick_remaining_game_microseconds'] = INTERVAL_US
                self.log.append((boundary, 'tick'))
            if self.now == end:
                break


def checks():
    count = 0
    def check(condition):
        nonlocal count
        assert condition
        count += 1
    def rejects(call):
        try:
            call()
        except (ValueError, KeyError):
            check(True)
            return
        raise AssertionError('Expected rejection')

    for source, starts in [('hunger', (17, 49, 97)), ('thirst', (17, 33, 57))]:
        for index, start in enumerate(starts):
            for raw, expected in [(start * 256 - 1, index), (start * 256, index + 1), (start * 256 + 1, index + 1)]:
                check(stage(source, raw) == expected)
    for asleep in (False, True):
        for hot in (False, True):
            p = fresh(); p['rate_context'] = dict(asleep=asleep, hot=hot)
            t = Timeline(p, []); t.advance(INTERVAL_US)
            check(t.payload['hunger_raw'] == (64 if asleep else 128))
            check(t.payload['thirst_raw'] == (64 if asleep else 128) + (20 if hot else 0))
    for kind, source, relief, addition in [('food', 'hunger', 4096, 28), ('water', 'thirst', 3840, 14)]:
        for raw in (0, 128, relief - 128, relief, relief + 128):
            p = fresh(); p[source + '_raw'] = raw; p['digestion'] = 250; resolve(p)
            t = Timeline(p, []); t.consume(kind)
            check(t.payload[source + '_raw'] == max(0, raw - relief))
            check(t.payload['digestion'] == 255 and t.stock[kind] == 1 and t.bytes.cursor == 0)
            t.stock[kind] = 0; before = deepcopy(t.__dict__); check(not t.consume(kind))
            check(t.payload == before['payload'] and t.now == 0)
    p = fresh(); p.update(hunger_raw=MAX_RAW, thirst_raw=MAX_RAW, digestion=130); resolve(p)
    p['hunger_penalties']['speed'] = 255
    t = Timeline(p, [128, 6, 0]); t.advance(INTERVAL_US)
    check(t.payload['hunger_raw'] == MAX_RAW and t.payload['thirst_raw'] == MAX_RAW)
    check(t.payload['hunger_penalties']['speed'] == 255 and t.bytes.cursor == 3)
    check(t.payload['digestion'] == 127 and t.payload['bloating_speed_penalty'] == 0)
    before = deepcopy(t.payload); t.advance(INTERVAL_US); check(t.payload == before and t.bytes.cursor == 3)

    p = fresh(); p.update(hunger_raw=97*256, thirst_raw=57*256, digestion=131); resolve(p)
    whole = Timeline(p, [128, 7, 6, 128, 0, 42, 0, 0, 0, 0])
    whole.events = [(INTERVAL_US, 0, 'effect_expiry'), (INTERVAL_US+1, 0, 'external_draw'), (2*INTERVAL_US, 0, 'food')]
    split = deepcopy(whole)
    whole.advance(3*INTERVAL_US)
    for endpoint in (1, INTERVAL_US-1, INTERVAL_US, INTERVAL_US, INTERVAL_US+1, 2*INTERVAL_US, 3*INTERVAL_US):
        split.advance(endpoint)
    check(whole.payload == split.payload and whole.bytes.cursor == split.bytes.cursor)
    check(whole.log == split.log and whole.walking_units == split.walking_units)
    failing = Timeline(p, [0]*10); failing.events = [(INTERVAL_US+1, 0, 'fail')]
    before = deepcopy(failing.__dict__); rejects(lambda: failing.advance(2*INTERVAL_US))
    check(failing.payload == before['payload'] and failing.bytes.cursor == 0 and failing.now == 0 and failing.bonus == before['bonus'])
    for mode in ('bloating', 'penalty', 'both'):
        p = fresh(); p['tick_remaining_game_microseconds'] = 3_750_000
        if mode in ('bloating', 'both'): p['digestion'] = 130; resolve(p)
        if mode == 'penalty': p['hunger_raw'] = 97*256
        t = Timeline(p, [128, 6]); t.bonus = 0
        if mode == 'both':
            t.base_speed = 12; t.bonus = 5; t.events = [(3_750_000, 0, 'effect_expiry')]
        t.advance(7_500_000); check(t.walking_units == Fraction(5, 2))
    # Consumption before a boundary removes eligibility; after it cannot undo draws.
    p = fresh(); p['hunger_raw'] = 97*256
    before_tick = Timeline(p, [128, 6]); before_tick.events = [(INTERVAL_US, 0, 'food')]
    before_tick.advance(INTERVAL_US); check(before_tick.bytes.cursor == 0)
    after_tick = Timeline(p, [128, 6]); after_tick.advance(INTERVAL_US); after_tick.consume('food')
    check(after_tick.bytes.cursor == 2 and after_tick.payload['hunger_penalties']['speed'] == 1)
    # Recovery clears only its source at integer 16, preserving generic penalties.
    after_tick.other_penalty = 254
    after_tick.payload['hunger_raw'] = 32*256
    after_tick.consume('food'); check(after_tick.payload['hunger_penalties']['speed'] == 0 and after_tick.other_penalty == 254)
    near_ceiling = Timeline(fresh(), []); near_ceiling.now = MAX_TIME-1
    near_ceiling.advance(MAX_TIME); check(near_ceiling.payload['tick_remaining_game_microseconds'] == INTERVAL_US-1)
    rejects(lambda: near_ceiling.advance(MAX_TIME+1))

    menu = json.loads((Path(__file__).resolve().parents[1] / 'data/tavern.json').read_text())
    for item in menu['items'].values():
        p = fresh(); p.update(hunger_raw=100*256, thirst_raw=60*256, digestion=100)
        buyer = Timeline(p, [0]*10); buyer.stock = {'food': 0, 'water': 0}
        check(buyer.purchase(item))
        ticks = item['minutes'] // 15
        check(buyer.payload['hunger_raw'] == 100*256 + ticks*128 - item['hunger']*256)
        check(buyer.payload['thirst_raw'] == 60*256 + ticks*128 - item['thirst']*256)
        check(buyer.payload['digestion'] == 100 - ticks*3 + item['hunger']*2)
        check(buyer.wallet == 100-item['copper'] and buyer.stock == dict(food=item['food'], water=item['water']))
    buyer = Timeline(fresh(), []); buyer.wallet = 0
    check(not buyer.purchase(menu['items']['chili']) and buyer.now == 0 and buyer.stock == {'food': 2, 'water': 2})
    buyer = Timeline(fresh(), []); buyer.now = MAX_TIME-1
    rejects(lambda: buyer.purchase(menu['items']['chili']))
    check(buyer.wallet == 100 and buyer.payload == fresh() and buyer.now == MAX_TIME-1)
    # Save an already-used stream at a non-tick boundary; preserve its cursor
    # separately from metabolism, just as the actual engine saves PCG state.
    p = fresh(); p.update(hunger_raw=100*256, thirst_raw=60*256)
    uninterrupted = Timeline(p, [128, 6, 0, 0, 128, 0])
    uninterrupted.advance(INTERVAL_US+1)
    continued = Timeline(json.loads(json.dumps(uninterrupted.payload)), uninterrupted.bytes.values)
    continued.bytes.cursor = uninterrupted.bytes.cursor
    continued.now = uninterrupted.now
    continued.advance(2*INTERVAL_US); uninterrupted.advance(2*INTERVAL_US)
    check(continued.payload == uninterrupted.payload and continued.bytes.cursor == uninterrupted.bytes.cursor)

    for version in range(3, 10):
        legacy = dict(version=version, needs=dict(hunger=18, thirst=16, extension=42),
                      character=dict(digestion=255.5, hunger=999.5, hunger_rate=3.5, speed_penalty=254, custom_note='keep'),
                      clock={'sentinel': version}, effects={'sentinel': version}, gameplay_random={'state': '-77'}, doors={'pair': True}, chapter='dungeon')
        original = deepcopy(legacy); converted = migrate(legacy)
        check(legacy == original and converted['metabolism']['digestion'] == 255)
        check(converted['metabolism']['hunger_raw'] == (0 if version == 3 else 18*256))
        check(converted['metabolism_legacy']['character_fields']['digestion'] == 255.5)
        check(converted['metabolism_legacy']['extra_needs'] == {'extension': 42})
        for key in ('clock', 'effects', 'gameplay_random', 'doors', 'chapter'):
            check(converted[key] == original[key])
        check(restore_envelope(json.loads(json.dumps(converted))) == converted)
        loaded = Timeline(converted['metabolism'], [0]*10); continuous = deepcopy(loaded)
        loaded.advance(INTERVAL_US//3)
        restored = Timeline(json.loads(json.dumps(loaded.payload)), [0]*10)
        restored.now = loaded.now; restored.advance(INTERVAL_US)
        continuous.advance(INTERVAL_US)
        check(restored.payload == continuous.payload)
    for invalid in (-1, 0.5, True, float('nan'), float('inf'), MAX_RAW+1):
        p = fresh(); p['hunger_raw'] = invalid; rejects(lambda: validate(p))
    for key, value in [('version', 2), ('digestion', 256), ('tick_remaining_game_microseconds', 0), ('bloating_speed_penalty', 4), ('rate_context', {'hot': 1, 'asleep': False})]:
        p = fresh(); p[key] = value; rejects(lambda: validate(p))
    p = fresh(); p['extra'] = 0; rejects(lambda: validate(p))
    p = fresh(); del p['hunger_penalties']['speed']; rejects(lambda: validate(p))
    p = fresh(); p['hunger_penalties']['speed'] = 1; rejects(lambda: validate(p))
    for mutation in ({'version': 11}, {'needs': {'hunger': 99, 'thirst': 16}}):
        bad = deepcopy(converted); bad.update(mutation); original = deepcopy(bad)
        rejects(lambda: restore_envelope(bad)); check(bad == original)
    bad = deepcopy(legacy); bad['metabolism'] = fresh(); rejects(lambda: migrate(bad))
    print(f'S125 integration research: {count} checks passed (not production runtime certification)')


if __name__ == '__main__':
    checks()
