"""Replay isolated candidate duration and rest branches. No game saves or runtime edits."""
from probe_s140_inns import cpu, code, globals_base, reg, collect


def put(offset, value, width=1):
    cpu.mem_write(globals_base + offset, value.to_bytes(width, "big"))


def get(offset, width=1):
    return int.from_bytes(cpu.mem_read(globals_base + offset, width), "big")


def run(start, end, count=40):
    cpu.emu_start(code + start, code + end, count=count)
    assert cpu.reg_read(reg.UC_M68K_REG_PC) == code + end


def duration(key, fatigue):
    put(0x2c0, ord(key))
    cpu.reg_write(reg.UC_M68K_REG_D0, 0)
    if key in "0D":
        run(0x382, 0x36a)
        return None
    run(0x382, 0x3a8)
    # Skip the external state check and register preservation, retaining D0.
    put(0x18e8, fatigue)
    run(0x3c8, 0x3dc)
    return get(0x1942), get(0x18e8)


def hour(threshold, draw, fatigue, hp):
    put(0x193e, threshold, 2)
    put(0x18e8, fatigue)
    put(0x18ca, hp, 4)
    put(0x1942, 1)
    cpu.reg_write(reg.UC_M68K_REG_D0, draw)
    run(0x420, 0x448)
    assert get(0x1942) == 0
    return get(0x18e8), get(0x18ca, 4)


def main():
    canonical, observed = collect()
    for hours, key in enumerate("123456789ABC", 1):
        assert duration(key, 20) == (hours, 20-hours)
        assert duration(key, 1) == (hours, 0)
    assert duration("0", 20) is None and duration("D", 20) is None
    # Compare a saved hour with an unchanged hour and midnight rollover.
    for old, new, target in [(10,10,0x3f2), (10,11,0x41c), (23,0,0x41c)]:
        put(0x1954, old, 2)
        put(0x1827, new)
        run(0x40e, target)
    for row in observed[:10]:
        threshold = row[-1]
        for draw in range(256):
            assert hour(threshold, draw, 10, 20) == ((4,26) if draw < threshold else (10,20))
    assert hour(255, 254, 2, 0xfffffffd) == (0, 0xffffffff)
    assert hour(255, 255, 2, 20) == (2, 20)
    _, fatigue = duration("2", 20)
    assert fatigue == 18
    assert hour(45, 45, fatigue, 10) == (18,10)
    assert hour(45, 44, 18, 10) == (12,16)
    print("Duration, hour changes, 2560 rest cases, saturation and mixed stay passed")


if __name__ == "__main__":
    main()
