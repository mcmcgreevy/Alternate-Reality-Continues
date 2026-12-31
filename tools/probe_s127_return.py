"""Bounded historical research. Supply hypothetical resident responses, never load media."""
from hashlib import sha256
from pathlib import Path

from unicorn import Uc, UC_ARCH_M68K, UC_MODE_BIG_ENDIAN
from unicorn import m68k_const as reg

MODULE = (Path(__file__).parent / "reference/s29-verified/module-13.bin").read_bytes()
assert sha256(MODULE).hexdigest() == "079d4a53184c9c063534024a9352bd7c4ad710af44fed5ff15819c08c033a53e"
BASE, GLOBAL = 0x10000, 0x70000


def replay(slot, failures):
    cpu = Uc(UC_ARCH_M68K, UC_MODE_BIG_ENDIAN)
    cpu.ctl_set_cpu_model(reg.UC_CPU_M68K_M68000)
    cpu.mem_map(0, 0x100000)
    cpu.mem_write(BASE, MODULE)
    cpu.reg_write(reg.UC_M68K_REG_SR, 0x2700)
    cpu.reg_write(reg.UC_M68K_REG_A7, 0x90000)
    cpu.reg_write(reg.UC_M68K_REG_A5, GLOBAL)
    cpu.mem_write(GLOBAL - 0x253e, bytes([46]))
    cpu.mem_write(GLOBAL + 0x184a, bytes([slot]))
    previous = bytes(range(1, 11))
    cpu.mem_write(GLOBAL + 0x183c, previous)
    cpu.mem_write(0x4a6, bytes([0, 7]))

    def reach(start, stop):
        cpu.emu_start(BASE + start, BASE + stop, count=100)
        assert cpu.reg_read(reg.UC_M68K_REG_PC) == BASE + stop

    # Each resident call has an inline selector word. Skip both on simulated return.
    # Fresh category state, with display dispatch left outside this probe.
    reach(0x0a, 0x42)
    reach(0x48, 0x8c)
    reach(0x8c, 0xf0)
    if slot >= 9:
        reach(0xf0, 0xc2)
        start = 0xca
    else:
        start = 0xf0
        for result in failures:
            reach(start, 0x120)
            assert cpu.reg_read(reg.UC_M68K_REG_D0) & 0xffff == 0x301
            cpu.reg_write(reg.UC_M68K_REG_D0, 0)  # request mismatch
            reach(0x124, 0x13a)
            assert cpu.mem_read(0x4a6, 2) == bytes([0, 1])
            cpu.reg_write(reg.UC_M68K_REG_D1, result)
            start = 0x13e
        reach(start, 0x164)
        start = 0x164
    reach(start, 0xe0)
    assert cpu.mem_read(GLOBAL - 0x400c, 2) == bytes([3, 1])
    assert cpu.mem_read(GLOBAL + 0x1832, 10) == previous
    assert cpu.mem_read(0x4a6, 2) == bytes([0, 7])
    print("slot", slot, "simulated D1", failures, "restored ten bytes")


if __name__ == "__main__":
    for character_slot in (0, 8):
        replay(character_slot, [1])
        replay(character_slot, [0, 1])
    replay(9, [])
