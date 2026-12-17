"""Replay candidate wallet fragments with synthetic coins and explicit call boundaries."""
from hashlib import sha256
from zipfile import ZipFile
from extract_s29_st_evidence import ARCHIVE, ZIP_SHA256, read_sectors
from probe_s140_inns import root, cpu, code, globals_base, reg, collect, data

wallet = (root / "tools/reference/s29-verified/module-05.bin").read_bytes()
assert sha256(wallet).hexdigest() == "8dcd198113217567d412f50af3ce7b2dd33a8981d14a8cde5b8545b319e56190"
resident = 0x30000
cpu.mem_write(resident, wallet)
cpu.reg_write(reg.UC_M68K_REG_A7, 0x90000)
coins = globals_base + 0x18d2


def run(base, start, stop):
    cpu.emu_start(base + start, base + stop, count=40)
    assert cpu.reg_read(reg.UC_M68K_REG_PC) == base + stop


def denominations(total):
    return b"".join(n.to_bytes(2, "big") for n in (total // 100, total // 10 % 10, total % 10))


def check():
    _, observations = collect()
    # Bootstrap listing starts at $62. A5 starts with a two-byte JMP opcode,
    # then each entry has a four-byte destination and two-byte module tag.
    assert sha256(ARCHIVE.read_bytes()).hexdigest() == ZIP_SHA256
    with ZipFile(ARCHIVE) as archive:
        sectors = read_sectors(archive.read(archive.namelist()[0]))
    boot = bytes(0x62) + b''.join(sectors[i] for i in range(43, 51))
    counts = [int.from_bytes(boot[i:i+2], 'big') for i in (0x45a, 0x6de)]
    counts.extend(boot[0x1ce+3:0x1ce+5])
    assert counts == [5, 8, 5, 4]
    for call, entry in [(0x32c, 0x1b5e), (0x358, 0x1b88)]:
        selector = int.from_bytes(data[call+2:call+4], 'big')
        index, remainder = divmod(selector - 2, 6)
        offset = 2 + 2 * (index - sum(counts))
        assert data[call:call+2] == bytes.fromhex('4e95') and remainder == 0
        assert int.from_bytes(wallet[offset:offset+2], 'big') == entry
    for marker, tier, factor, quote, _ in observations:
        cpu.mem_write(globals_base + 0x1940, factor.to_bytes(2, "big"))
        cpu.reg_write(reg.UC_M68K_REG_D0, 2*tier)
        run(code, 0x2f6, 0x314)
        # Skip display, confirmation and dispatch. Keep the emulated balance in D0.
        for change in (-1, 0, 139):
            before = denominations(quote + change)
            cpu.mem_write(coins, before)
            rates = globals_base + 0x18ea
            cpu.mem_write(rates, bytes([128,148]))
            run(resident, 0x1b5e, 0x1b86)
            if change < 0:
                run(code, 0x330, 0x474)
                assert cpu.mem_read(coins, 6) == before
                assert cpu.mem_read(rates, 2) == bytes([128,148])
            else:
                run(code, 0x330, 0x358)
                run(resident, 0x1b88, 0x1bca)
                assert cpu.mem_read(coins, 6) == denominations(change), (marker, tier, change)
                assert cpu.mem_read(rates, 2) == bytes([64,84])
                run(code, 0x454, 0x46c)
                assert cpu.mem_read(rates, 2) == bytes([128,148])
    print("210 candidate wallet fragment checks passed")


if __name__ == "__main__":
    check()
