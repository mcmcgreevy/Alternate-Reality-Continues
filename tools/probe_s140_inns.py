"""S140 price comparison. Run with tools/reference/s29-python on PYTHONPATH."""
import csv
import hashlib
import re
from pathlib import Path
from unicorn import Uc, UC_ARCH_M68K, UC_MODE_BIG_ENDIAN, m68k_const as reg

root = Path(__file__).resolve().parents[1]
source = (root / "assets/documentation/kroah-city-st-v2/establishmentsInns.html").read_bytes().decode("latin1").splitlines()
data = (root / "tools/reference/s29-verified/module-08.bin").read_bytes()
assert hashlib.sha256(data).hexdigest() == "4715fc75819f02d8774b596109859941ea586cf89dc7ad20c1e9d9e6a3e6c561"
cpu = Uc(UC_ARCH_M68K, UC_MODE_BIG_ENDIAN)
cpu.ctl_set_cpu_model(reg.UC_CPU_M68K_M68000)
cpu.mem_map(0, 0x100000)
code, globals_base = 0x10000, 0x70000
cpu.mem_write(code, data)
cpu.reg_write(reg.UC_M68K_REG_A5, globals_base)


def fields(line):
    return [value.strip() for value in re.split('<[^>]+>', source[line-1]) if value.strip()]


def word(offset):
    return int.from_bytes(cpu.mem_read(globals_base + offset, 2), 'big')


def collect():
    canonical, observed = [], []
    for marker in range(7):
        inn, percent = fields(142 + marker)[:2]
        factor = data[0x20ae+2*marker:0x20b0+2*marker]
        cpu.mem_write(globals_base + 0x1940, factor)
        for tier in range(10):
            room, base, threshold = fields(120 + tier)[:3]
            exact = int(base) * int(percent.split()[0])
            canonical.append([inn, room, base, percent, f"{exact/100:.2f}", threshold])
            cpu.reg_write(reg.UC_M68K_REG_D0, tier * 2)
            cpu.emu_start(code+0x2f6, code+0x314, count=20)
            quote = word(0x1938)
            assert quote == int(base) * int.from_bytes(factor, 'big') // 256
            assert word(0x193e) == int(threshold)
            # Enter with a synthetic balance. Stop before any service effects.
            for balance, stop in [(quote-1, 0x474), (quote, 0x33c), (quote+5, 0x33c)]:
                cpu.reg_write(reg.UC_M68K_REG_D0, balance)
                cpu.emu_start(code+0x330, code+stop, count=4)
                assert cpu.reg_read(reg.UC_M68K_REG_PC) == code+stop
                assert cpu.reg_read(reg.UC_M68K_REG_D0) == (balance-quote) & 0xffffffff
            observed.append([marker, tier, int.from_bytes(factor,'big'), quote, word(0x193e)])
    return canonical, observed


if __name__ == "__main__":
    prices, results = collect()
    for label, header, rows in [
        ("canonical", "inn room base factor exact_coppers rest_out_of_256", prices),
        ("candidate", "marker tier_zero_based factor_over_256 quote rest_out_of_256", results),
    ]:
        with (root / f"docs/S140_{label}.csv").open("w", newline="", encoding="utf8") as out:
            writer = csv.writer(out, lineterminator="\n")
            writer.writerow(header.split())
            writer.writerows(rows)
    print("70 quotes and thresholds, 210 funds checks passed")
