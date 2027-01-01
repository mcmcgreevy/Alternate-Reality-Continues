"""Candidate ST movement and return, with resident services isolated."""
from probe_s127_return import MODULE, BASE, GLOBAL, reg, sha256
from probe_s108_st_passage import SOURCE, EXPECTED_HASH
from unicorn import Uc, UC_ARCH_M68K, UC_MODE_BIG_ENDIAN
from extract_s29_st_evidence import read_sectors

CITY = SOURCE.read_bytes()
assert sha256(CITY).hexdigest() == EXPECTED_HASH
SPECIAL = 0x30000
RESIDENT = 0x40000
LOADER = 0x50000
STREET = 0x20000
STREET_CODE = SOURCE.with_name('module-07.bin').read_bytes()
assert sha256(STREET_CODE).hexdigest() == '7661b0e3538639151dd1fc1db50c330c835e67aa1aaee30a07d1fa259f0391b6'
LOAD_CODE = SOURCE.with_name('module-06.bin').read_bytes()
assert sha256(LOAD_CODE).hexdigest() == 'fadae541871e04858ac3568209b189796ec741f60389aa2fbcd9d77deaab07a6'
sectors = read_sectors((SOURCE.parents[1] / 's29-city-candidate.stx').read_bytes())
boot = b''.join(sectors[i] for i in range(43, 51))
assert sha256(boot).hexdigest() == '64e86317334eea5f6b63afbddc89443fd6453c69c2a80891afe9328c4da906c6'


def check(x, heading, command, speed, slot, *, y=8, destination=(24, 8),
          source_cell=None, target_cell=0x2e06, blocked=False, street_input=False):
    # Cell words combine the marker byte and the category byte. A street
    # bearing a scenario marker must still take the ordinary City path.
    reverse_fixture = (x, y) == (24, 8)
    if source_cell is None:
        source_cell = 0x2e06 if reverse_fixture else 0x3300
    blocked = blocked or reverse_fixture
    cpu = Uc(UC_ARCH_M68K, UC_MODE_BIG_ENDIAN)
    cpu.ctl_set_cpu_model(reg.UC_CPU_M68K_M68000)
    cpu.mem_map(0, 0x100000)
    cpu.mem_write(BASE, CITY)
    cpu.mem_write(STREET, STREET_CODE)
    cpu.mem_write(SPECIAL, MODULE)
    cpu.mem_write(RESIDENT + 0x62, boot)
    cpu.mem_write(LOADER, LOAD_CODE)
    cpu.reg_write(reg.UC_M68K_REG_SR, 0x2700)
    cpu.reg_write(reg.UC_M68K_REG_A7, 0x90000)
    cpu.reg_write(reg.UC_M68K_REG_A5, GLOBAL)

    def write(offset, value, size=2):
        cpu.mem_write(GLOBAL + offset, value.to_bytes(size, 'big'))

    def read(offset, size=2):
        return int.from_bytes(cpu.mem_read(GLOBAL + offset, size), 'big')

    def run(start, stop, base=BASE):
        target = GLOBAL + 0xf2e if stop is None else base + stop
        cpu.emu_start(base + start, target, count=3000)
        assert cpu.reg_read(reg.UC_M68K_REG_PC) == target, hex(start)

    def service(start, stop):
        run(start, stop, SPECIAL)

    def category(start, selector):
        run(start, None)
        assert read(0xf30) == selector, hex(read(0xf30))

    def record_roundtrip(expected_cell):
        # Exercise both record arguments and resident copy loops. Substitute
        # a clean payload buffer for physical media, without touching any save.
        saved = read(0x1830, 24)
        run(0xdd2, 0xde0)
        assert cpu.reg_read(reg.UC_M68K_REG_D0) == 0xb6 + slot
        assert cpu.reg_read(reg.UC_M68K_REG_A0) == GLOBAL + 0x1800
        cpu.reg_write(reg.UC_M68K_REG_A4, 0x60000)
        run(0xc92, 0xc9c, RESIDENT)
        cpu.mem_write(GLOBAL + 0x1800, bytes(510))
        write(0x184a, slot, 1)
        run(0x196, 0x1a4, LOADER)
        assert cpu.reg_read(reg.UC_M68K_REG_D0) == 0xb6 + slot
        destination = cpu.reg_read(reg.UC_M68K_REG_A0)
        assert destination == GLOBAL + 0x1800
        cpu.reg_write(reg.UC_M68K_REG_A4, destination)
        cpu.reg_write(reg.UC_M68K_REG_A0, 0x60000)
        run(0xc92, 0xc9c, RESIDENT)
        run(0x1d6, 0x1f6, LOADER)
        run(0x246, 0x25e)
        assert read(0x1830, 24) == saved
        assert read(-0x253e) == expected_cell

    write(0x1830, heading)
    write(0x1832, x)
    write(0x1834, y)
    # Start at the last fractional unit before the attempted crossing.
    dx, dy = destination[0] - x, destination[1] - y
    if reverse_fixture:
        dx, dy = 1, 0
    assert abs(dx) + abs(dy) == 1
    write(0x1838, 17 if not dx else (35 if dx > 0 else 0))
    write(0x183a, 17 if not dy else (35 if dy > 0 else 0))
    write(0x1846, source_cell & 31, 1)
    write(0x184a, slot, 1)
    write(0x2c2, command, 1)
    write(0x18ab, speed, 1)
    run(0x2098, 0x20b2)
    run(0x1150, 0x11a2)
    assert read(-0x253e) == source_cell
    if slot < 8:
        record_roundtrip(source_cell)
    before = read(0x1830, 12)
    if street_input:
        # Normalized movement command after input dispatch, sober status.
        assert source_cell & 31 == 0
        run(0x29a, 0x2d0, STREET)
        assert STREET_CODE[0x2d2:0x2d4] == bytes.fromhex('8092')
        assert read(0x2c2, 1) == command
    if blocked:
        category(0xfc2, 0x81b8 + 24 * (source_cell & 31))
        assert (read(0x1832), read(0x1834), read(0x1830)) == (x,y,heading)
        assert read(0x183c, 10) == before & ((1 << 80) - 1)
        return

    run(0xfc2, 0x10c2)
    assert (read(0x1832), read(0x1834)) == destination and read(0x1830) == heading
    assert read(-0x253e) == target_cell
    assert read(0x183c, 10) == before & ((1 << 80) - 1)
    if target_cell == 0x3808:
        # S131: verify the actual index selected, stopping before guild services.
        guild = SOURCE.with_name('module-15.bin').read_bytes()
        assert sha256(guild).hexdigest() == '6c2c2738fe15eb862f92adf6df7c65da95d877a81a4a78d71c883aabdb8b8cbb'
        category(0x10c6, 0x81be)
        run(0x2d8, 0x2e0, STREET)
        category(0x2bc, 0x8272)
        cpu.mem_write(SPECIAL, guild)
        run(0xa, 0x36, SPECIAL)
        assert read(0x1938) == 1 and read(0x1936) == 2
        return
    if source_cell & 31 == 8:
        # Injected reverse movement only. No claim that the guild offers it.
        category(0x10c6, 0x827e)
        return
    if target_cell & 31 == 0:
        if source_cell & 31 == 6:
            # Injected gate exit. This tests movement only, not whether
            # the scenario interface ever offers a movement command.
            category(0x10c6, 0x824e)
            service(0x70, 0x82)
            service(0x86, 0x8a)
            category(0x2bc, 0x81b2)
        else:
            category(0x10c6, 0x81b8)
        assert read(-0x400c) == 0
        if slot < 8:
            record_roundtrip(target_cell)
        return
    if target_cell == 0x2e06:
        handler, request, disk_label = 0xf0, 0x301, b'Arena'
    elif target_cell in (0x2f06, 0x3006):
        handler, request, disk_label = 0xf6, 0x501, b'Palace'
    else:
        # Only these three full cell words are verified gate targets.
        assert target_cell in (0x4906, 0x4a46, 0x4b46)
        handler, request, disk_label = 0x102, 0x401, b'Wilderness'
    # Omit marker display and screen refresh. Execute City leave.
    category(0x10c6, 0x81be)
    run(0x2d8, 0x2e0, STREET)
    category(0x2bc, 0x8242)
    service(0xa, 0x42)
    category(0x2ca, 0x8248)
    service(0x48, handler)
    if slot == 9:
        service(handler, 0xc2)
        service(0xca, 0xe0)
    else:
        service(handler, 0x120)
        for key in (0x20, 0x1b):
            # Supply a failed sector read at the hardware boundary.
            assert cpu.reg_read(reg.UC_M68K_REG_D0) & 0xffff == request
            run(0x824, 0x84e, RESIDENT)
            cpu.reg_write(reg.UC_M68K_REG_D0, 1)
            run(0x852, 0x790, RESIDENT)
            assert cpu.reg_read(reg.UC_M68K_REG_D0) == 0
            service(0x124, 0x13a)
            run(0xa8a, 0xad8, RESIDENT)
            assert read(-0x4004, 1) == 1
            assert bytes(cpu.mem_read(RESIDENT + 0xd8c + read(-0x4002), len(disk_label))) == disk_label
            cpu.reg_write(reg.UC_M68K_REG_D0, key)
            run(0xae0, 0xb02, RESIDENT)
            run(0xb06, 0xb0c, RESIDENT)
            service(0x13e, 0x120 if key == 0x20 else 0xe0)
    assert read(-0x400c) == request
    # $8098 is the fourth entry at module05 base $86.
    assert MODULE[0xe2:0xe4].hex() == '8098'
    run(int.from_bytes(CITY[8:10], 'big'), 0x10c2)
    assert read(-0x253e) == source_cell
    category(0x10c6, 0x824e)
    service(0x70, 0x82)
    service(0x86, 0x8a)
    category(0x2bc, 0x81b2)
    assert read(0x1830, 12) == before
    if slot < 8:
        record_roundtrip(source_cell)
    assert bytes(cpu.mem_read(BASE, len(CITY))) == CITY


if __name__ == '__main__':
    for speed in (6, 60, 108):
        for slot in (*range(8), 9):
            check(25, 3, 1, speed, slot)
            check(25, 1, 2, speed, slot)
            check(24, 1, 1, speed, slot)
            check(24, 3, 2, speed, slot)
    print('54 westbound restores, 54 eastbound blocks, 144 buffered record checks passed')
