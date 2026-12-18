"""S116 refinement. Replay bounded ST candidate fragments with synthetic RAM."""
from hashlib import sha256
from probe_s124_penalties import tracked, fill, values, CODE
from probe_s29_st_effects import DIRECTORY
import probe_s140_sleep as inn

assert sha256((DIRECTORY / 'module-05.bin').read_bytes()).hexdigest() == (
    '8dcd198113217567d412f50af3ce7b2dd33a8981d14a8cde5b8545b319e56190')


def stage(raw, rate=128, gate=128, target=6):
    p = tracked((gate << 8) | target, 8)
    for owner in ('generic', 'hunger', 'thirst', 'fatigue'):
        fill(p, owner, 2)
    p.write(0x18e8, raw, 2)
    p.write(0x18ec, rate)
    p.observation_stops = {CODE + 0x2010}
    p.fragment(0x1ffe, 0x2010)
    for owner in ('generic', 'hunger', 'thirst'):
        assert values(p, owner) == [2]*7
    return p.read(0xf12, 2), p.draws, values(p, 'fatigue')


def check():
    for boundary in (40, 41, 72, 73, 96, 97):
        for delta in (-1, 0, 1):
            raw = boundary*256 + delta
            index = sum(raw >= n*256 for n in (41, 73, 97))
            for rate in (0, 128):
                status, draws, penalties = stage(raw, rate)
                assert status == [0, 91, 104, 117][index]
                active = index == 3 and rate != 0
                assert draws == ([128, 6] if active else [])
                assert penalties == ([0]*7 if not index else [2]*6 + [2+active])
    for gate in (0,127,128,255):
        for target in range(7):
            _, draws, penalties = stage(97*256, gate=gate, target=target)
            assert draws == ([gate,target] if gate >= 128 else [gate])
            assert penalties == [2 + (gate >= 128 and i == target) for i in range(7)]
    p = tracked(0x8007, 8)
    p.write(0x18ec, 128)
    p.call(0x22b8)
    assert p.draws[:2] == [128, 7] and len(p.draws) > 2 and (p.draws[-1] & 7) < 7
    p = tracked(0x8000, 8)
    p.write(0x18ec, 128)
    fill(p, 'fatigue', 255)
    p.call(0x22b8)
    assert values(p, 'fatigue') == [0] + [255]*6
    for raw, rate in [(255,128),(0,148),(0,160),(0,180),(255*256,128),(65535,128)]:
        p = tracked()
        p.write(0x18e8, raw, 2)
        p.write(0x18ec, rate)
        p.fragment(0x1eb4, 0x1ec4)
        result = p.read(0x18e8, 2)
        assert result == (raw+rate if raw+rate <= 65535 else 65280 + (raw+rate)%256)
        print('raw, rate, candidate result:', raw, rate, result)
    inn.put(0x18e9, 128)
    assert inn.duration('2', 1) == (2, 0)
    assert inn.get(0x18e9) == 128
    assert inn.hour(45, 44, 2, 10) == (0, 16)
    assert inn.get(0x18e9) == 128
    print('36 stage and recovery cases, 28 gate/target cases and fractional probes passed')


if __name__ == '__main__':
    check()
