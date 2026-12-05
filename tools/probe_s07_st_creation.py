"""Probe unchanged ST candidate creation fragments with synthetic RAM.

Run extract_s29_st_evidence.py first. Dependencies are the existing S29
Capstone/Unicorn research environment. No OS, input or RNG routines are mocked;
fragments stop before external calls. This is not a full-game boot trace.
"""
import hashlib
import json
import struct

from capstone import Cs, CS_ARCH_M68K, CS_MODE_BIG_ENDIAN, CS_MODE_M68K_000
from unicorn import Uc, UC_ARCH_M68K, UC_MODE_BIG_ENDIAN
from unicorn import m68k_const as registers
from extract_s29_st_evidence import ROOT, ZIP_SHA256, IMAGE_SHA256

DIRECTORY = ROOT / 'tools/reference/s29-verified'
MODULE_HASH = 'fadae541871e04858ac3568209b189796ec741f60389aa2fbcd9d77deaab07a6'
CODE = 0x10000
GLOBAL = 0x70000


class CreationProbe:
    def __init__(self, code, fill=0):
        self.cpu = Uc(UC_ARCH_M68K, UC_MODE_BIG_ENDIAN)
        self.cpu.ctl_set_cpu_model(registers.UC_CPU_M68K_M68000)
        self.cpu.mem_map(0, 0x100000)
        self.cpu.mem_write(CODE, code)
        self.cpu.mem_write(GLOBAL + 0x1800, bytes([fill]) * 0x1000)
        self.cpu.reg_write(registers.UC_M68K_REG_SR, 0x2700)
        self.cpu.reg_write(registers.UC_M68K_REG_A5, GLOBAL)
        self.cpu.reg_write(registers.UC_M68K_REG_A7, 0xff000)

    def write(self, offset, data):
        self.cpu.mem_write(GLOBAL + offset, bytes(data))

    def read(self, offset, width=1):
        return int.from_bytes(self.cpu.mem_read(GLOBAL + offset, width), 'big')

    def fragment(self, begin, end):
        self.cpu.emu_start(CODE + begin, CODE + end, count=10000)
        assert self.cpu.reg_read(registers.UC_M68K_REG_PC) == CODE + end


def main():
    manifest = json.loads((DIRECTORY / 'manifest.json').read_text())
    assert manifest['archive_sha256'] == ZIP_SHA256
    assert manifest['image_sha256'] == IMAGE_SHA256
    code = (DIRECTORY / 'module-06.bin').read_bytes()
    assert hashlib.sha256(code).hexdigest() == MODULE_HASH
    targets = list(struct.unpack_from('>24H', code, 0x87a))
    assert targets[:8] == [0x1898, 0x18a2, 0x1870, 0x187a,
                          0x1884, 0x188e, 0x18cd, 0x18d7]
    results = {}
    for label, upper, copper in [('minimum', 3, 63), ('maximum', 24, 252),
                                  ('mixed', 13, 157)]:
        probe = CreationProbe(code)
        probe.write(-0x3d3c, [upper] * 7 + [copper])
        probe.fragment(0x426, 0x49e)
        values = dict(hp=probe.read(0x18ca, 4), max_hp=probe.read(0x18ce, 4),
                      required_experience=probe.read(0x18c6, 4),
                      stealth=probe.read(0x186c), speed=probe.read(0x18ac),
                      gold=probe.read(0x18d2, 2), copper=probe.read(0x18d6, 2),
                      food=probe.read(0x18de), water=probe.read(0x18df),
                      rates=[probe.read(x) for x in range(0x18ea, 0x18ed)],
                      source_x=probe.read(0x1832, 2), source_y=probe.read(0x1834, 2))
        assert values == dict(hp=upper, max_hp=upper, required_experience=200,
                             stealth=22, speed=13, gold=1, copper=copper,
                             food=3, water=3, rates=[128, 128, 128],
                             source_x=35, source_y=36)
        results[label] = values

    # Prove what this fragment does NOT initialize. Zero-filled emulation alone
    # would misleadingly turn untouched fields into claimed historical defaults.
    probe = CreationProbe(code, fill=0x5a)
    probe.write(-0x3d3c, [13] * 7 + [157])
    probe.fragment(0x426, 0x49e)
    untouched = [0x18e4, 0x18e5, 0x18e6, 0x18e7, 0x18e8, 0x18e9,
                 0x1872, 0x1873, 0x18c6, 0x18ca, 0x18ce, 0x1830]
    assert all(probe.read(offset) == 0x5a for offset in untouched)
    results['sentinel'] = {'untouched_offsets': [hex(x) for x in untouched],
                           'limitation': 'Caller clearing must be traced before claiming full-width defaults.'}

    # Original acceptance chooses one of two scrolling buffers at phase 9.
    # Verify every phase, including the boundary, for all eight lanes together.
    selection = []
    for phase in range(17):
        probe = CreationProbe(code)
        probe.write(-0x3d3c, range(3, 11))
        probe.write(-0x3d34, range(13, 21))
        probe.write(-0x3d2c, [phase] * 8)
        probe.fragment(0x3d0, 0x3f6)
        selected = [probe.read(-0x3d34 + lane) for lane in range(8)]
        assert selected == list(range(13, 21) if phase < 9 else range(3, 11))
        assert all(probe.read(-0x3d2c + lane) == 0 for lane in range(8))
        selection.append(dict(phase=phase, selected=selected))
    results['selection_phases'] = selection

    decoder = Cs(CS_ARCH_M68K, CS_MODE_BIG_ENDIAN | CS_MODE_M68K_000)
    lines = ['; Candidate module 06 offsets; inline dispatch words are data.',
             '; SHA-256 ' + MODULE_HASH]
    for begin, end in [(0x2fa, 0x366), (0x3a0, 0x49e), (0x4d2, 0x576),
                       (0x80e, 0x87a)]:
        position = begin
        while position < end:
            instruction = next(decoder.disasm(code[position:end], position, count=1))
            line = f'{position:04x}: {instruction.bytes.hex():20} {instruction.mnemonic} {instruction.op_str}'
            position += instruction.size
            if instruction.bytes == b'\x4e\x95':
                line += f' [dispatch ${code[position:position+2].hex()}]'
                position += 2
            lines.append(line)
        assert position == end
    (DIRECTORY / 's07-creation-routines.asm').write_text('\n'.join(lines) + '\n', encoding='utf-8')
    report = dict(module_sha256=MODULE_HASH, archive_sha256=ZIP_SHA256,
                  image_sha256=IMAGE_SHA256, target_offsets=[hex(x) for x in targets],
                  results=results, scenarios=21,
                  limitation='Synthetic RAM, no full boot, no RNG/input dispatch execution or wall-clock measurement.')
    output = ROOT / 'tests/fixtures/s07_st_creation_results.json'
    output.write_text(json.dumps(report, indent=2) + '\n', encoding='utf-8')
    print(f'S07 ST creation: 21 scenarios passed; {output}')


if __name__ == '__main__':
    main()
