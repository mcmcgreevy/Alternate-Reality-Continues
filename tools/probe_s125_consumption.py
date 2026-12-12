"""Observe unchanged ST candidate provision consumption with synthetic RAM.

No display/input dispatch, elapsed time, or complete game execution is claimed.
Empty-stock execution stops before the display call; stocked execution returns.
"""
import argparse
import hashlib
import json
from pathlib import Path

from probe_s124_penalties import tracked
from probe_s29_st_effects import CODE, STOP, GLOBAL, registers
from extract_s29_st_evidence import ARCHIVE, ZIP_SHA256

ROOT = Path(__file__).resolve().parents[1]
FIXTURE = ROOT / 'tests/fixtures/s125_consumption_results.json'


def consume(kind, need_raw, digestion, stock):
    probe = tracked()
    offset, need_field, stock_field, relief, added = (
        (0xc4a, 0x18e4, 0x18de, 16, 28) if kind == 'food'
        else (0xc6e, 0x18e6, 0x18df, 15, 14))
    probe.write(need_field, need_raw, 2)
    probe.write(0x18ed, digestion)
    probe.write(stock_field, stock)
    # Sentinel unrelated state: source-owned penalties and clock phases must
    # not be cleared/advanced by these isolated item routines.
    probe.write(0x1874, 11)
    probe.write(0x1876, 12)
    before_phase = [probe.read(field, 2) for field in (0xf0e, 0xf26, 0xf28)]
    before_rng = bytes(probe.cpu.mem_read(GLOBAL + 0xefc, 6))
    probe.observation_stops = {CODE + 0xc92, STOP}
    probe.set_register('A7', 0xff000)
    probe.cpu.mem_write(0xff000, STOP.to_bytes(4, 'big'))
    probe.cpu.emu_start(CODE + offset, STOP, count=1000)
    end = probe.cpu.reg_read(registers.UC_M68K_REG_PC)
    assert end == (STOP if stock else CODE + 0xc92)
    expected_raw = max(0, (need_raw >> 8) - relief) * 256 + (need_raw & 255) if stock else need_raw
    assert probe.read(need_field, 2) == expected_raw
    assert probe.read(0x18ed) == (min(255, digestion + added) if stock else digestion)
    assert probe.read(stock_field) == max(0, stock - 1)
    assert [probe.read(field, 2) for field in (0xf0e, 0xf26, 0xf28)] == before_phase
    assert bytes(probe.cpu.mem_read(GLOBAL + 0xefc, 6)) == before_rng and probe.draws == []
    assert probe.read(0x1874) == 11 and probe.read(0x1876) == 12
    return dict(kind=kind, before=dict(need_raw=need_raw, digestion=digestion, stock=stock),
                after=dict(need_raw=probe.read(need_field, 2), digestion=probe.read(0x18ed), stock=probe.read(stock_field)),
                exit='return' if stock else 'before_empty_stock_display',
                phases_rng_and_penalty_sentinels_unchanged=True)


def observe():
    assert hashlib.sha256(ARCHIVE.read_bytes()).hexdigest() == ZIP_SHA256
    rows = []
    for kind, relief, added in [('food', 16, 28), ('water', 15, 14)]:
        for need_raw in (0, 128, (relief - 1) * 256 + 128, relief * 256, relief * 256 + 128, 255 * 256 + 255):
            for digestion in (0, 128 - added, 255 - added, 256 - added, 255):
                rows.append(consume(kind, need_raw, digestion, 2))
        rows.append(consume(kind, 128, 127, 0))
    return dict(archive_sha256=ZIP_SHA256,
                module_05_sha256='8dcd198113217567d412f50af3ce7b2dd33a8981d14a8cde5b8545b319e56190',
                limits='Isolated original item routines; no keyboard/display/status scheduler or new/load lifecycle.',
                observations=rows)


if __name__ == '__main__':
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--write', action='store_true')
    args = parser.parse_args()
    result = observe()
    if args.write:
        FIXTURE.write_text(json.dumps(result, indent=2) + '\n', encoding='utf-8')
    else:
        assert result == json.loads(FIXTURE.read_text(encoding='utf-8'))
    print(f"S125 consumption: {len(result['observations'])} original-code scenarios passed")
