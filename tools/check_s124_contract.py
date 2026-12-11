"""Executable S124 contract examples, NOT production gameplay.

The supplied first due time is a fixture input, not a new-game timing policy.
Caps/isolated bloating were explicitly approved December 11, 2026.
S125 still owns integration with consumption, other RNG users and saved games.
"""
from copy import deepcopy

STAT_ORDER = ('strength', 'intelligence', 'wisdom', 'skill', 'stamina', 'charisma', 'speed')
INTERVAL_US = 15 * 60 * 1_000_000


class ByteDraws:
    """Finite injected uniform-byte outcomes; production RNG adapter is S125's."""
    def __init__(self, values):
        assert all(isinstance(value, int) and 0 <= value <= 255 for value in values)
        self.values = tuple(values)
        self.cursor = 0

    def draw(self):
        if self.cursor >= len(self.values):
            raise AssertionError('Fixture exhausted; unexpected draw consumption')
        value = self.values[self.cursor]
        self.cursor += 1
        return value


def penalty_attempt(contributions, random_bytes):
    if random_bytes.draw() < 128:
        return
    while True:
        target_index = random_bytes.draw() & 7
        if target_index <= 6:
            break
    contributions[target_index] = min(255, contributions[target_index] + 1)


class PenaltyContract:
    def __init__(self, first_due_us, draws):
        assert first_due_us > 0
        self.now_us = 0
        self.next_due_us = first_due_us
        self.draws = draws
        self.hunger = [0] * 7
        self.thirst = [0] * 7
        self.other = [0] * 7
        self.bloating = 0

    def advance_to(self, end_us, starving=False, parched=False):
        assert end_us >= self.now_us
        while self.next_due_us <= end_us:
            # A due attempt is consumed even if the selected owned byte is at
            # its cap. Skip neither the gate nor target draws based on stats.
            if starving:
                penalty_attempt(self.hunger, self.draws)
            if parched:
                penalty_attempt(self.thirst, self.draws)
            self.next_due_us += INTERVAL_US
        self.now_us = end_us

    def recover(self, owner):
        assert owner in ('hunger', 'thirst')
        setattr(self, owner, [0] * 7)

    def set_digestion(self, digestion):
        assert 0 <= digestion <= 255
        self.bloating = 4 if digestion >= 128 else 0

    def total_penalties(self):
        # Keep source contributions separate even if a future presentation or
        # effective-stat policy imposes a bound on the aggregate.
        return [self.other[index] + self.hunger[index] + self.thirst[index]
                + (self.bloating if stat == 'speed' else 0)
                for index, stat in enumerate(STAT_ORDER)]

    def snapshot(self):
        return dict(now_us=self.now_us, next_due_us=self.next_due_us,
            hunger=list(self.hunger), thirst=list(self.thirst), other=list(self.other),
            bloating=self.bloating, draw_cursor=self.draws.cursor)


def check_examples():
    checks = 0
    def check(value):
        nonlocal checks
        assert value
        checks += 1

    # Exhaustive raw gate boundary and unbiased mask membership.
    for gate in range(256):
        draws = ByteDraws([gate, 6])
        owned = [0] * 7
        penalty_attempt(owned, draws)
        check(owned == [0] * 6 + [int(gate >= 128)])
        check(draws.cursor == (2 if gate >= 128 else 1))
    for target in range(7):
        draws = ByteDraws([128, 7, 255, target])
        owned = [0] * 7
        penalty_attempt(owned, draws)
        check(owned == [int(index == target) for index in range(7)])
        check(draws.cursor == 4)
    check([sum((raw & 7) == target for raw in range(256)) for target in range(7)] == [32] * 7)

    # Cap still consumes all prescribed draws; future outcomes remain aligned.
    draws = ByteDraws([128, 0, 128, 6])
    owned = [255] + [0] * 6
    penalty_attempt(owned, draws)
    penalty_attempt(owned, draws)
    check(owned == [255] + [0] * 5 + [1] and draws.cursor == 4)

    sample_draws = [128, 7, 0, 127, 255, 6, 128, 1, 0, 0, 128, 3]
    uninterrupted = PenaltyContract(INTERVAL_US, ByteDraws(sample_draws))
    uninterrupted.advance_to(31 * 60 * 1_000_000, starving=True, parched=True)
    split = PenaltyContract(INTERVAL_US, ByteDraws(sample_draws))
    for minute in [14, 15, 15, 16, 29, 30, 31]:
        split.advance_to(minute * 60 * 1_000_000, starving=True, parched=True)
    check(uninterrupted.snapshot() == split.snapshot())
    check(split.hunger == [1, 0, 0, 0, 0, 0, 1])
    check(split.thirst == [0, 1, 0, 0, 0, 0, 0] and split.draws.cursor == 8)
    # A detached copy represents exact in-memory state continuation, not the
    # production JSON/migration implementation that remains S125/S115 work.
    restored = deepcopy(split)
    split.advance_to(46 * 60 * 1_000_000, starving=True, parched=True)
    restored.advance_to(46 * 60 * 1_000_000, starving=True, parched=True)
    check(split.snapshot() == restored.snapshot())

    empty = PenaltyContract(INTERVAL_US, ByteDraws([]))
    empty.advance_to(31 * 60 * 1_000_000)
    check(empty.draws.cursor == 0 and empty.next_due_us == 3 * INTERVAL_US)
    # Recovery must preserve the other need, non-metabolism penalties and RNG.
    split.other = [7] * 7
    before = split.snapshot()
    split.recover('hunger')
    check(split.hunger == [0] * 7 and split.thirst == before['thirst'])
    check(split.other == before['other'] and split.draws.cursor == before['draw_cursor'])
    for baseline in [0, 7, 252, 254, 255]:
        split.other[6] = baseline
        for digestion in [128, 255, 128]:
            split.set_digestion(digestion)
            check(split.bloating == 4 and split.other[6] == baseline)
        for digestion in [127, 0, 127]:
            split.set_digestion(digestion)
            check(split.bloating == 0 and split.other[6] == baseline)
    print(f'S124 contract examples: {checks} checks passed (research only)')


if __name__ == '__main__':
    check_examples()
