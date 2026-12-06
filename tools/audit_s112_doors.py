"""Derived door-candidate inventory; numeric matches are not historical approval."""
import csv
import hashlib
import json
from collections import Counter
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]


def main():
    source_paths = ['data/maps/city.json', 'data/maps/dungeon.json',
                    'docs/s05/directional-pairs.csv']
    historical = {}
    with (ROOT / source_paths[2]).open(newline='', encoding='utf-8') as stream:
        for row in csv.DictReader(stream):
            historical[(int(row['x']), int(row['y']), row['direction'])] = row
    approved = {(10, 30, 'S'), (11, 31, 'E'), (10, 32, 'E')}
    rows = []
    pair_totals = {}
    for chapter in ('city', 'dungeon'):
        cells = json.loads((ROOT / f'data/maps/{chapter}.json').read_text())['cells']
        pair_totals[chapter] = 0
        for key, cell in cells.items():
            x, y = map(int, key.split(','))
            for direction, dx, dy, face, reverse in [('E', 1, 0, 1, 3), ('S', 0, 1, 2, 0)]:
                neighbor = cells.get(f'{x + dx},{y + dy}')
                if neighbor is None:
                    continue
                pair_totals[chapter] += 1
                forward_code, reverse_code = cell['edges'][face], neighbor['edges'][reverse]
                prior = historical.get((x, y, direction), {}) if chapter == 'city' else {}
                candidate = [int(prior[k]) for k in ('candidate_forward', 'candidate_reverse')] if prior else []
                # Include any current examinable/unsupported/service doorway or
                # candidate ordinary face, including asymmetric opposite faces.
                door_codes = set(range(3, 13)) | set(range(27, 34))
                if not ({forward_code, reverse_code} & door_codes or 3 in candidate):
                    continue
                if chapter == 'city' and (x, y, direction) in approved:
                    disposition = 'approved_shared_S108'
                elif forward_code == reverse_code == 3:
                    disposition = ('numeric_candidate_only' if candidate == [3, 3]
                                   else 'hold_candidate_conflict' if candidate
                                   else 'hold_Dungeon_content_review')
                else:
                    disposition = 'exclude_from_blanket_normalization'
                rows.append(dict(chapter=chapter, x=x, y=y, direction=direction,
                                 neighbor_x=x+dx, neighbor_y=y+dy,
                                 current_forward=forward_code, current_reverse=reverse_code,
                                 candidate_forward=candidate[0] if candidate else '',
                                 candidate_reverse=candidate[1] if candidate else '',
                                 location=cell.get('location'), neighbor_location=neighbor.get('location'),
                                 disposition=disposition))
    rows.sort(key=lambda r: (r['chapter'], r['y'], r['x'], r['direction']))
    output = ROOT / 'docs/s112'
    output.mkdir(exist_ok=True)
    with (output / 'door-candidates.csv').open('w', newline='', encoding='utf-8') as stream:
        writer = csv.DictWriter(stream, fieldnames=list(rows[0]))
        writer.writeheader()
        writer.writerows(rows)
    summary = dict(source_sha256={p: hashlib.sha256((ROOT / p).read_bytes()).hexdigest() for p in source_paths},
                   interior_pairs=pair_totals,
                   dispositions={chapter: dict(Counter(r['disposition'] for r in rows if r['chapter'] == chapter))
                                 for chapter in ('city', 'dungeon')},
                   limitation='Interior adjacency inventory only. No semantic certification, outer-edge review, original lifecycle trace or Dungeon exception approval.')
    assert sum(r['disposition'] == 'approved_shared_S108' for r in rows) == 3
    assert pair_totals['city'] == 8064
    (output / 'inventory-summary.json').write_text(json.dumps(summary, indent=2) + '\n', encoding='utf-8')
    # Semantic context narrows the numeric matches, but is not by itself a
    # historical interaction proof. Canonical crop review is recorded separately.
    with (ROOT / 'docs/s05/candidate-st-cells.csv').open(newline='', encoding='utf-8') as stream:
        candidate_cells = {(int(r['x']), int(r['y'])): r for r in csv.DictReader(stream)}
    reviewed = []
    for row in rows:
        if row['disposition'] != 'numeric_candidate_only':
            continue
        record = dict(row)
        first = candidate_cells[row['x'], row['y']]
        second = candidate_cells[row['neighbor_x'], row['neighbor_y']]
        record.update(type_a=first['candidate_type_low5'], type_b=second['candidate_type_low5'],
                      marker_a=first['candidate_marker'], marker_b=second['candidate_marker'])
        if any(int(cell['candidate_type_low5']) != 0 or int(cell['candidate_marker']) in (73, 74, 75)
               for cell in (first, second)):
            record['review'] = 'hold_service_scenario_gate'
        elif row['location'] in (7, 8) or row['neighbor_location'] in (7, 8):
            record['review'] = 'hold_secret_context'
        else:
            record['review'] = 'ordinary_candidate_image_review'
        reviewed.append(record)
    with (output / 'city-semantic-review.csv').open('w', newline='', encoding='utf-8') as stream:
        writer = csv.DictWriter(stream, fieldnames=list(reviewed[0]))
        writer.writeheader()
        writer.writerows(reviewed)
    assert len(reviewed) == 73
    print(json.dumps(summary, indent=2))


if __name__ == '__main__':
    main()
