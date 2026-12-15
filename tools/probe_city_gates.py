"""Run with the same Unicorn installation and verified modules as S108."""
from hashlib import sha256
from probe_s108_st_passage import SOURCE, EXPECTED_HASH, CODE, GLOBAL, run_face
from unicorn import Uc, UC_ARCH_M68K, UC_MODE_BIG_ENDIAN, m68k_const as reg


def lookup(data, marker, start):
    # Stop before the resident text call. A0 must point to the selected record.
    cpu = Uc(UC_ARCH_M68K, UC_MODE_BIG_ENDIAN)
    cpu.ctl_set_cpu_model(reg.UC_CPU_M68K_M68000)
    cpu.mem_map(0, 0x100000)
    cpu.mem_write(CODE, data)
    cpu.reg_write(reg.UC_M68K_REG_A5, GLOBAL)
    cpu.mem_write(GLOBAL - 0x253e, bytes([marker]))
    cpu.emu_start(CODE + start, CODE + start + 16, count=10)
    assert cpu.reg_read(reg.UC_M68K_REG_PC) == CODE + start + 16
    return cpu.reg_read(reg.UC_M68K_REG_A0) - CODE


def cell(data, x, y):
    offset = 0x34a4 + y * 256 + x * 4
    return data[offset:offset + 4]


def face(record, direction):
    return (record[direction // 2] >> (4 * (direction % 2))) & 15


def main():
    data = SOURCE.read_bytes()
    assert sha256(data).hexdigest() == EXPECTED_HASH
    city = SOURCE.with_name("module-07.bin").read_bytes()
    assert sha256(city).hexdigest() == "7661b0e3538639151dd1fc1db50c330c835e67aa1aaee30a07d1fa259f0391b6"
    for offset in (0xa4, 0x158, 0x1f8, 0x2e2, 0x34a):
        assert city[offset:offset+6] == bytes.fromhex("0c2d005fdac2")
    for x, y, marker, name, incoming, outgoing in (
        (35, 36, 45, b"Floating Gate.", [0]*4, [3, 0, 0, 0]),
        (31, 27, 44, b"Acrinimiril's Gate.", [13, 5, 13, 13], [13, 5, 13, 13]),
    ):
        record = cell(data, x, y)
        assert record[2:] == bytes([marker, 0])
        for start in (0x24e, 0x10b2):
            address = lookup(data, marker, start)
            assert data[address+7:].startswith(name + bytes([0xb8, 0xff]))
        print(name.decode(), hex(address), "marker", marker)
        for direction, (dx, dy) in enumerate(((0,-1), (1,0), (0,1), (-1,0))):
            neighbor = cell(data, x+dx, y+dy)
            entry = face(neighbor, (direction+2) % 4)
            exit_code = face(record, direction)
            assert (entry, exit_code) == (incoming[direction], outgoing[direction])
            for code in (entry, exit_code):
                assert run_face(data, code)["crossed"] == (marker == 45 or direction == 1)
            print("NESW"[direction], "in", entry, "out", exit_code)


if __name__ == "__main__":
    main()
