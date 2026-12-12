"""S125 source/menu inventory and proposed-relief examples; no production gameplay.

Pending stage/max/phase choices are not assumed. Zero-floor arithmetic is a
proposal comparison, not the candidate's fractional-underflow behavior.
Default compares the captured source inventory; --write deliberately refreshes it.
"""
import argparse
import hashlib
import json
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
FIXTURE = ROOT / 'tests/fixtures/s125_source_inventory.json'
MEALS = {'chili': (6, 12), 'pemmican': (4, 8), 'soup': (8, 16), 'sandwich': (8, 16)}


def inventory():
    catalog = json.loads((ROOT / 'assets/documentation/catalog.json').read_text(encoding='cp1252'))
    hashes = {}
    for name in ['characterItems', 'characterMetabolism', 'establishmentsTaverns', 'characterStats']:
        filename = f'kroah-city-st-v2/{name}.html'
        entry = next(item for item in catalog['documents'] if item.get('file') == filename)
        digest = hashlib.sha256((ROOT / 'assets/documentation' / filename).read_bytes()).hexdigest()
        assert digest == entry['sha256'], filename
        hashes[filename] = digest
    menu = json.loads((ROOT / 'data/tavern.json').read_text(encoding='utf-8'))
    expected_ids = set(MEALS) | {'food_packet', 'water_flask', 'water'}
    assert set(menu['items']) == expected_ids, 'New item needs an explicit integration adapter'
    assert set().union(*(set(items) for items in menu['menus'])) == expected_ids
    rows = {}
    for name, item in menu['items'].items():
        hunger, digestion = MEALS.get(name, (0, 0))
        thirst = 8 if name == 'water' else 0
        food = int(name in ('food_packet', 'pemmican'))
        water = int(name == 'water_flask')
        assert (item['hunger'], item['thirst'], item['food'], item['water']) == (hunger, thirst, food, water)
        rows[name] = dict(hunger_relief=hunger, thirst_relief=thirst,
                         digestion_added=digestion, food_grant=food, water_grant=water)
    return dict(canonical_source_hashes=hashes, tavern_adapters=rows,
                packet=dict(hunger_relief_raw=4096, digestion_added=28),
                flask=dict(thirst_relief_raw=3840, digestion_added=14),
                limits='Source-linked transcription; not original-code consumption execution or runtime certification.')


def check_use_examples():
    # Comparison arithmetic for the proposed exact-subtraction zero floor.
    # S125 original-code probes separately show candidate integer-byte underflow
    # retains fractions. These examples neither approve nor reproduce that edge.
    checks = 0
    for relief, digestion_added in [(4096, 28), (3840, 14)]:
        for before in [0, 1, 255, relief - 1, relief, relief + 1, relief + 128]:
            after = max(0, before - relief)
            assert before - after == min(before, relief)
            assert after >= 0
            assert 40 + digestion_added < 128
            checks += 3
        assert max(0, relief + 128 - relief) == 128
        checks += 1
    assert MEALS['pemmican'] == (4, 8)  # Its packet grant is not consumed.
    assert 28 != 2 * 16  # Packets have their own rule, unlike tavern meals.
    checks += 2
    return checks


if __name__ == '__main__':
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--write', action='store_true')
    args = parser.parse_args()
    result = inventory()
    if args.write:
        FIXTURE.write_text(json.dumps(result, indent=2) + '\n', encoding='utf-8')
    else:
        assert result == json.loads(FIXTURE.read_text(encoding='utf-8'))
    print(f'S125: 4 catalog hashes, 7 menu adapters, {check_use_examples()} arithmetic checks passed')
