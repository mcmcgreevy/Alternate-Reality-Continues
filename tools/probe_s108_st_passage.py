"""Execute the bounded ST candidate face-crossing branch, not the full game.

Stop before arrival callbacks/rendering: this proves local passage eligibility and
local writes only, not door animation or global persistence/closing behavior.
"""
import hashlib
import json
from pathlib import Path

from unicorn import Uc, UC_ARCH_M68K, UC_MODE_BIG_ENDIAN, UC_HOOK_CODE, UC_HOOK_MEM_WRITE
from unicorn import m68k_const as reg

ROOT = Path(__file__).resolve().parents[1]
CODE, GLOBAL = 0x10000, 0x70000
SOURCE = ROOT / 'tools/reference/s29-verified/module-05.bin'
EXPECTED_HASH = '8dcd198113217567d412f50af3ce7b2dd33a8981d14a8cde5b8545b319e56190'


def run_face(data, face):
    cpu = Uc(UC_ARCH_M68K, UC_MODE_BIG_ENDIAN)
    cpu.ctl_set_cpu_model(reg.UC_CPU_M68K_M68000)
    cpu.mem_map(0, 0x100000)
    cpu.mem_write(CODE, data)
    cpu.reg_write(reg.UC_M68K_REG_SR, 0x2700)
    cpu.reg_write(reg.UC_M68K_REG_A5, GLOBAL)
    cpu.reg_write(reg.UC_M68K_REG_A0, CODE + 0x1a0e)
    cpu.reg_write(reg.UC_M68K_REG_A1, CODE + 0x1a02)
    cpu.reg_write(reg.UC_M68K_REG_D2, 0)
    cpu.reg_write(reg.UC_M68K_REG_D7, 0)
    fractional_offset = int.from_bytes(data[0x19e6:0x19e8], 'big', signed=True)
    coordinate_offset = int.from_bytes(data[0x19de:0x19e0], 'big', signed=True)
    cpu.reg_write(reg.UC_M68K_REG_D5, fractional_offset & 0xffffffff)
    cpu.mem_write(GLOBAL + coordinate_offset, (20).to_bytes(2, 'big'))
    shift = int.from_bytes(data[0x1a0e:0x1a10], 'big')
    view_word = (face << shift).to_bytes(2, 'big')
    cpu.mem_write(GLOBAL - 0x2540, view_word)
    writes, trace = [], []

    def instruction(machine, address, size, _):
        trace.append(address - CODE)
        if address in (CODE + 0x10a8, CODE + 0x10f0):
            machine.emu_stop()

    def written(machine, access, address, size, value, _):
        writes.append({'a5_offset': address - GLOBAL, 'size': size, 'value': value})

    cpu.hook_add(UC_HOOK_CODE, instruction)
    cpu.hook_add(UC_HOOK_MEM_WRITE, written)
    cpu.emu_start(CODE + 0x1058, CODE + len(data), count=100)
    coordinate = int.from_bytes(cpu.mem_read(GLOBAL + coordinate_offset, 2), 'big')
    crossed = trace[-1] == 0x10a8
    assert crossed == (face < 7)
    assert (coordinate != 20) == crossed
    assert bytes(cpu.mem_read(GLOBAL - 0x2540, 2)) == view_word
    assert bytes(cpu.mem_read(CODE, len(data))) == data
    return {'face': face, 'crossed': crossed, 'coordinate_before': 20,
            'coordinate_after': coordinate, 'trace': [f'{pc:04x}' for pc in trace],
            'writes': writes, 'view_face_unchanged': True, 'module_and_map_bytes_unchanged': True}


def main():
    data = SOURCE.read_bytes()
    assert hashlib.sha256(data).hexdigest() == EXPECTED_HASH
    result = {'source_sha256': EXPECTED_HASH, 'entry': 'module05 $1058',
              'stop_before': ['module05 $10a8 arrival handling', 'module05 $10f0 blocked continuation'],
              'cases': [run_face(data, face) for face in range(16)],
              'conclusion': 'This branch crosses face 3 without a separate open flag and does not rewrite the source face. The remake directional open-key model is not established by this evidence.',
              'limits': 'Isolated branch with initialized movement registers; excludes earlier input, arrival callbacks and rendering. Does not prove full-game animation, automatic closing or persistent state elsewhere.'}
    output = ROOT / 'docs/s108/st-passage-probe.json'
    output.write_text(json.dumps(result, indent=2) + '\n', encoding='utf-8')
    print('16 face cases passed; door face 3 crosses without an open flag in the bounded branch.')


if __name__ == '__main__':
    main()
