"""Execute unchanged ST candidate penalty/RNG/recovery fragments for S124.

Uses synthetic RAM and pinned code; no engine or RNG calls are replaced.
Default compares observations with the committed fixture. --write regenerates.
"""
import argparse
import hashlib
import json
from pathlib import Path

from unicorn import UC_HOOK_CODE
from probe_s123_metabolism import prepared
from probe_s29_st_effects import CODE, GLOBAL, registers
from extract_s29_st_evidence import ARCHIVE, ZIP_SHA256

ROOT = Path(__file__).resolve().parents[1]
FIXTURE = ROOT / 'tests/fixtures/s124_penalty_results.json'
STAT_ORDER = ['strength', 'intelligence', 'wisdom', 'skill', 'stamina', 'charisma', 'speed']
SLOTS = dict(generic=0x1873, hunger=0x1874, fatigue=0x1875, thirst=0x1876, bonus=0x1872)


def tracked(seed=0x12345678, rotation=18):
    probe = prepared()
    probe.write(0xefc, seed, 4)
    probe.write(0xf00, rotation & 0xffff, 2)
    probe.draws = []
    probe.observation_stops = set()
    def trace_random_byte(cpu, address, size, user_data):
        if address in probe.observation_stops:
            cpu.emu_stop()
            return
        # Every byte helper path converges here, before restoring preserved registers.
        if address == CODE + 0x1c20:
            probe.draws.append(cpu.reg_read(registers.UC_M68K_REG_D0) & 255)
    # A persistent instruction observer enforces fragment boundaries even when
    # Unicorn reuses translated blocks across different start/end addresses.
    probe.cpu.hook_add(UC_HOOK_CODE, trace_random_byte)
    return probe


def values(probe, owner):
    return [probe.read(SLOTS[owner] + 10 * index) for index in range(7)]


def fill(probe, owner, value):
    for index in range(7):
        probe.write(SLOTS[owner] + 10 * index, value)


def snapshot(probe):
    return dict(owners={owner: values(probe, owner) for owner in SLOTS},
        rng_word=probe.read(0xefc, 4), rng_rotation=probe.read(0xf00, 2),
        draws=list(probe.draws), status_countdown=probe.read(0xf28, 2))


def stage(probe, owner, raw_value):
    field, start, end = ((0x18e4, 0x1fda, 0x1fec) if owner == 'hunger'
                         else (0x18e6, 0x1fec, 0x1ffe))
    probe.write(field, raw_value, 2)
    # Includes the real status table, indirect callback and unmodified RNG helper.
    probe.observation_stops = {CODE + end}
    probe.fragment(start, end)
    probe.observation_stops = set()


def status_observation(probe):
    # Execute the real status cadence gate. Stop before the unrelated entity scan.
    probe.observation_stops = {CODE + 0x1ece, CODE + 0x1ee2}
    probe.cpu.emu_start(CODE + 0x1ed0, CODE + 0x1ee4, count=20)
    pc = probe.cpu.reg_read(registers.UC_M68K_REG_PC)
    probe.observation_stops = set()
    assert pc in [CODE + 0x1ece, CODE + 0x1ee2]
    if pc == CODE + 0x1ee2:
        # Reproduce the inspected hunger-before-thirst caller order, with other
        # statuses neutral. This is bounded dispatch, not full-game execution.
        stage(probe, 'hunger', 97 * 256)
        stage(probe, 'thirst', 57 * 256)
        return True
    return False


def observe():
    assert hashlib.sha256(ARCHIVE.read_bytes()).hexdigest() == ZIP_SHA256
    source_root = ROOT / 'assets/documentation'
    catalog = json.loads((source_root / 'catalog.json').read_text(encoding='cp1252'))
    hashes = {}
    for name in ['characterMetabolism', 'characterStats', 'technicalNotes']:
        filename = f'kroah-city-st-v2/{name}.html'
        entry = next(item for item in catalog['documents'] if item.get('file') == filename)
        digest = hashlib.sha256((source_root / filename).read_bytes()).hexdigest()
        assert digest == entry['sha256']
        hashes[filename] = digest
    results = dict(archive_sha256=ZIP_SHA256, canonical_source_hashes=hashes, stat_order=STAT_ORDER)
    targets = []
    for owner, routine in [('hunger', 0x2290), ('thirst', 0x22b2)]:
        for target in range(7):
            # Cached bytes are genuine RNG inputs: gate=128, target=0..6.
            # No instruction hook injects values or bypasses the random routine.
            probe = tracked(0x8000 | target, 8)
            probe.call(routine)
            expected = [int(index == target) for index in range(7)]
            assert values(probe, owner) == expected and probe.draws == [128, target]
            other_owner = 'thirst' if owner == 'hunger' else 'hunger'
            assert values(probe, other_owner) == [0] * 7
            targets.append(dict(owner=owner, target=STAT_ORDER[target], **snapshot(probe)))
    results['all_targets'] = targets

    gates = []
    for gate in [0, 127, 128, 255]:
        probe = tracked((gate << 8) | 6, 8)
        probe.call(0x2290)
        assert probe.draws == ([gate, 6] if gate >= 128 else [gate])
        assert values(probe, 'hunger') == [0] * 6 + [int(gate >= 128)]
        gates.append(dict(gate=gate, **snapshot(probe)))
    results['gate_boundaries'] = gates

    probe = tracked(0x8007, 8)
    probe.call(0x2290)
    assert probe.draws[:2] == [128, 7] and len(probe.draws) > 2
    assert (probe.draws[-1] & 7) <= 6
    results['target_rejection'] = snapshot(probe)

    probe = tracked(0x8000, 8)
    probe.write(SLOTS['hunger'], 255)
    probe.call(0x2290)
    assert values(probe, 'hunger')[0] == 0
    results['penalty_byte_overflow'] = snapshot(probe)

    results['recovery_and_intermediate_stages'] = []
    for owner in ['hunger', 'thirst']:
        for raw_value in [16 * 256 + 255, 17 * 256, (96 if owner == 'hunger' else 56) * 256 + 255,
                          (97 if owner == 'hunger' else 57) * 256]:
            probe = tracked(0x8000, 8)
            for source, initial in [('generic', 7), ('hunger', 3), ('fatigue', 5), ('thirst', 9), ('bonus', 11)]:
                fill(probe, source, initial)
            before = snapshot(probe)
            stage(probe, owner, raw_value)
            after = snapshot(probe)
            for source in SLOTS:
                if source != owner:
                    assert after['owners'][source] == before['owners'][source]
            if raw_value < 17 * 256:
                assert values(probe, owner) == [0] * 7 and probe.draws == []
            elif raw_value < (97 if owner == 'hunger' else 57) * 256:
                assert after['owners'] == before['owners'] and probe.draws == []
            else:
                expected = list(before['owners'][owner])
                expected[0] += 1
                assert values(probe, owner) == expected and probe.draws == [128, 0]
            results['recovery_and_intermediate_stages'].append(dict(owner=owner, raw_value=raw_value, before=before, after=after))

    results['bloating_cycles'] = []
    for baseline in [0, 7, 252, 254, 255]:
        probe = tracked()
        probe.write(0x18af, baseline)
        for source, initial in [('hunger', 3), ('fatigue', 5), ('thirst', 9), ('bonus', 11)]:
            fill(probe, source, initial)
        observations = []
        for digestion in [128, 255, 128, 127, 0, 128, 127]:
            probe.write(0x18ed, digestion)
            probe.fragment(0x1f52, 0x1f84)
            observations.append(dict(digestion=digestion, generic_speed_penalty=probe.read(0x18af),
                                     bloated=bool(probe.read(0x1934) & 128)))
        assert observations[0]['generic_speed_penalty'] == min(255, baseline + 4)
        assert observations[1]['generic_speed_penalty'] == observations[0]['generic_speed_penalty']
        assert observations[3]['generic_speed_penalty'] == max(0, min(255, baseline + 4) - 4)
        assert probe.draws == []
        for source, initial in [('hunger', 3), ('fatigue', 5), ('thirst', 9), ('bonus', 11)]:
            assert values(probe, source) == [initial] * 7
        results['bloating_cycles'].append(dict(baseline=baseline, observations=observations))

    results['status_cadence_and_chunking'] = []
    for accelerated, chunks in [(False, [3600]), (False, [12, 58, 3530]), (True, [15]), (True, [1, 4, 10])]:
        probe = tracked()
        probe.write(0x1801, int(accelerated))
        updates = 0
        for chunk in chunks:
            for _ in range(chunk):
                try:
                    updates += int(status_observation(probe))
                except Exception as error:
                    raise RuntimeError(f'Cadence failure after {updates} updates; PC={probe.cpu.reg_read(registers.UC_M68K_REG_PC):x}; SP={probe.cpu.reg_read(registers.UC_M68K_REG_A7):x}; state={snapshot(probe)}') from error
        assert updates == (15 if accelerated else 60)
        results['status_cadence_and_chunking'].append(dict(accelerated=accelerated, chunks=chunks,
            status_updates=updates, final=snapshot(probe)))
    for first, second in [(0, 1), (2, 3)]:
        assert results['status_cadence_and_chunking'][first]['final'] == results['status_cadence_and_chunking'][second]['final']
    return results


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument('--write', action='store_true')
    args = parser.parse_args()
    results = observe()
    if args.write:
        FIXTURE.write_text(json.dumps(results, indent=2) + '\n', encoding='utf-8')
        print(f'Wrote S124 evidence to {FIXTURE}')
    else:
        assert results == json.loads(FIXTURE.read_text(encoding='utf-8')), 'Evidence differs from captured results'
        print('S124 original-code penalty evidence: PASS')


if __name__ == '__main__':
    main()
