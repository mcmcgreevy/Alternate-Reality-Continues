"""S123: execute pinned ST candidate numerical fragments with synthetic RAM.

No OS, input, full-game, penalty RNG or consumption execution is claimed.
Use existing tools/reference/s29-python dependencies and extracted modules.
--write records observations; default checks the committed evidence fixture.
"""
import argparse
import hashlib
import json
from pathlib import Path
from unicorn import UC_HOOK_CODE

from probe_s32_st_timing import TimingProbe
from probe_s29_st_effects import CODE, GLOBAL, DIRECTORY, synthetic_entity, registers
from extract_s29_st_evidence import ARCHIVE, ZIP_SHA256, IMAGE_SHA256

ROOT = Path(__file__).resolve().parents[1]
FIXTURE = ROOT / 'tests/fixtures/s123_metabolism_results.json'


def prepared():
    probe = TimingProbe(synthetic_entity())
    # Execute the original four countdown initialization writes, not guessed phases.
    probe.fragment(0x21c, 0x234)
    probe.write(0x18ea, 128)
    probe.write(0x18eb, 128)
    return probe


def snapshot(probe):
    return dict(countdown=probe.read(0xf26, 2), hunger_raw=probe.read(0x18e4, 2),
                thirst_raw=probe.read(0x18e6, 2), digestion=probe.read(0x18ed))


def stage(need, raw_value):
    probe = prepared()
    field, start, output_field = ((0x18e4, 0x1fda, 0xf16) if need == 'hunger'
                                 else (0x18e6, 0x1fec, 0xf14))
    probe.write(field, raw_value, 2)
    # Stop at the indirect callback jump, before recovery/RNG side effects.
    probe.fragment(start, 0x20c6)
    return dict(status_code=probe.read(output_field, 2),
                callback_offset=probe.cpu.reg_read(registers.UC_M68K_REG_A1) - CODE)


def observe():
    assert hashlib.sha256(ARCHIVE.read_bytes()).hexdigest() == ZIP_SHA256
    manifest = json.loads((DIRECTORY / 'manifest.json').read_text(encoding='utf-8'))
    assert manifest['archive_sha256'] == ZIP_SHA256 and manifest['image_sha256'] == IMAGE_SHA256
    code = (DIRECTORY / 'module-05.bin').read_bytes()
    expected_hash = '8dcd198113217567d412f50af3ce7b2dd33a8981d14a8cde5b8545b319e56190'
    assert hashlib.sha256(code).hexdigest() == expected_hash
    results = dict(module_05_sha256=expected_hash, archive_sha256=ZIP_SHA256,
                   extracted_image_sha256=IMAGE_SHA256)
    # The existing catalog contains legacy Windows-1252 punctuation. Read its
    # ASCII filenames/hashes without modifying or silently rewriting the archive.
    catalog = json.loads((ROOT / 'assets/documentation/catalog.json').read_text(encoding='cp1252'))
    canonical_files = ['kroah-city-st-v2/characterMetabolism.html',
                       'kroah-city-st-v2/characterItems.html',
                       'kroah-city-st-v2/technicalNotes.html']
    results['canonical_source_hashes'] = {}
    for filename in canonical_files:
        entry = next(item for item in catalog['documents'] if item.get('file') == filename)
        digest = hashlib.sha256((ROOT / 'assets/documentation' / filename).read_bytes()).hexdigest()
        assert digest == entry['sha256']
        results['canonical_source_hashes'][filename] = digest
    probe = prepared()
    results['initial_countdowns'] = dict(effect=probe.read(0xf0e, 2),
        accumulation=probe.read(0xf26, 2), status=probe.read(0xf28, 2),
        calendar=probe.read(0xf2a, 2))
    assert results['initial_countdowns'] == dict(effect=6, accumulation=25, status=12, calendar=70)

    # Full accumulation subroutine, with zero alcohol state and supplied rates.
    rates = []
    for rate in [0, 64, 128, 148]:
        for initial in [0, 0x00ff, 0x1000, 0xff00, 0xff80, 0xffff]:
            probe = prepared()
            probe.write(0xf26, 1, 2)
            probe.write(0x18ea, rate)
            probe.write(0x18eb, rate)
            probe.write(0x18e4, initial, 2)
            probe.write(0x18e6, initial, 2)
            probe.call(0x1e34)
            # Original overflow sets only the integer byte, preserving wrapped fraction.
            summed = initial + rate
            expected = summed if summed <= 0xffff else 0xff00 | (summed & 0xff)
            assert probe.read(0x18e4, 2) == probe.read(0x18e6, 2) == expected
            rates.append(dict(rate_raw=rate, initial_raw=initial, **snapshot(probe)))
    results['fixed_point_accumulation'] = rates

    decay = []
    for value in [0, 1, 2, 3, 4, 127, 128, 130, 131, 255]:
        probe = prepared()
        probe.write(0xf26, 1, 2)
        probe.write(0x18ed, value)
        probe.call(0x1e34)
        assert probe.read(0x18ed) == max(0, value - 3)
        decay.append(dict(before=value, after=probe.read(0x18ed)))
    results['digestion_decay'] = decay

    results['cadence'] = {}
    for accelerated, observations in [(False, 7225), (True, 31)]:
        probe = prepared()
        probe.write(0x1801, int(accelerated))
        update_calls = []
        for call_index in range(1, observations + 1):
            before = probe.read(0x18e4, 2)
            probe.call(0x1e34)
            if probe.read(0x18e4, 2) != before:
                update_calls.append(call_index)
        expected = [1, 16, 31] if accelerated else [25, 3625, 7225]
        assert update_calls == expected
        results['cadence']['accelerated' if accelerated else 'ordinary'] = dict(
            calls_observed=observations, update_calls=update_calls, final=snapshot(probe))
    # Accelerated path subtracts 240, then a further 1 if no carry/zero occurred.
    probe = prepared()
    probe.write(0xf26, 3600, 2)
    probe.write(0x1801, 1)
    probe.call(0x1e34)
    assert probe.read(0xf26, 2) == 3359
    results['accelerated_remaining_after_one_call'] = 3359

    results['status_gate'] = {}
    for accelerated in [False, True]:
        probe = prepared()
        probe.write(0x1801, int(accelerated))
        updates = []
        def stop_at_gate(cpu, address, size, user_data):
            if address in [CODE + 0x1ece, CODE + 0x1ee2]:
                cpu.emu_stop()
        probe.cpu.hook_add(UC_HOOK_CODE, stop_at_gate)
        for call_index in range(1, 133):
            # Observe arrival at status body or early RTS, before any other subsystem.
            probe.set_register('A7', 0xff000)
            probe.cpu.emu_start(CODE + 0x1ed0, CODE + 0x1ee4, count=20)
            pc = probe.cpu.reg_read(registers.UC_M68K_REG_PC)
            if pc == CODE + 0x1ee2:
                updates.append(call_index)
            elif pc != CODE + 0x1ece:
                raise AssertionError(f'Unexpected gate PC {pc:x}')
        assert updates == (list(range(1, 133)) if accelerated else [12, 72, 132])
        results['status_gate']['accelerated' if accelerated else 'ordinary'] = updates

    results['stages'] = {}
    for need, thresholds in [('hunger', [16, 48, 96]), ('thirst', [16, 32, 56])]:
        samples = sorted({0, 0xffff} | {value * 256 + offset
            for value in thresholds for offset in [-1, 0, 1, 255, 256]})
        results['stages'][need] = [dict(raw_value=value, **stage(need, value)) for value in samples]
    results['stage_table_bytes'] = dict(hunger=code[0x20c8:0x20e0].hex(), thirst=code[0x20e0:0x20f8].hex())
    results['bloating_threshold'] = []
    for value in [0, 127, 128, 255]:
        probe = prepared()
        probe.write(0x18ed, value)
        probe.fragment(0x1f52, 0x1f84)
        flag = bool(probe.read(0x1934) & 128)
        assert flag == (value >= 128)
        results['bloating_threshold'].append(dict(digestion=value, bloated=flag,
            speed_penalty=probe.read(0x18af)))

    results['chunked_observations'] = []
    for chunks in [[7200], [25, 3575, 1, 3599]]:
        probe = prepared()
        for chunk in chunks:
            for _ in range(chunk):
                probe.call(0x1e34)
        results['chunked_observations'].append(dict(chunks=chunks, final=snapshot(probe)))
    assert results['chunked_observations'][0]['final'] == results['chunked_observations'][1]['final']
    return results


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument('--write', action='store_true')
    args = parser.parse_args()
    results = observe()
    if args.write:
        FIXTURE.write_text(json.dumps(results, indent=2) + '\n', encoding='utf-8')
        print(f'Wrote S123 evidence to {FIXTURE}')
    else:
        assert results == json.loads(FIXTURE.read_text(encoding='utf-8')), 'Evidence differs from fixture'
        print('S123 pinned numerical evidence: PASS')


if __name__ == '__main__':
    main()
