"""Finite exact-refinement and endpoint simulation checks. Standard library only."""
from collections import Counter, defaultdict
from fractions import Fraction
from itertools import product


def frequencies(counts):
    total = sum(counts.values())
    return tuple(sorted((key, Fraction(mass, total)) for key, mass in counts.items() if mass))


def partition(signatures):
    palette = {}
    return {node: palette.setdefault(sig, len(palette)) for node, sig in signatures.items()}


def summaries(tables):
    """Tables indexed by context. Cells are (physical pair, word1, word2)."""
    colors = [partition({(r, cell[seat+1]): cell[seat+1][-1]
                         for r, table in enumerate(tables) for cell in table})
              for seat in range(2)]
    rounds = 0
    while True:
        updated = []
        for seat in range(2):
            rows = defaultdict(Counter)
            for r, table in enumerate(tables):
                for (x, h1, h2), mass in table.items():
                    own, other = (h1, h2) if seat == 0 else (h2, h1)
                    rows[r, own][x, colors[1-seat][r, other]] += mass
            updated.append(partition({node: (old, frequencies(rows[node]))
                                      for node, old in colors[seat].items()}))
        split = any(len(set(now.values())) > len(set(old.values()))
                    for now, old in zip(updated, colors))
        colors = updated
        if not split:
            break
        rounds += 1

    for side in colors:
        observed = {}
        for (_, word), color in side.items():
            if observed.setdefault(word, color) != color:
                return 'word conflict', colors, rounds
    common = None
    for r, table in enumerate(tables):
        law = Counter()
        for (x, h1, h2), mass in table.items():
            law[x, colors[0][r, h1], colors[1][r, h2]] += mass
        normalized = frequencies(law)
        if common is not None and common != normalized:
            return 'different laws', colors, rounds
        common = normalized
    return 'accepted', colors, rounds


BITS = list(product(range(2), repeat=2))
STATES = list(product(BITS, repeat=2))


def rows(flip):
    good, bad = flip.denominator - flip.numerator, flip.numerator
    return {x: {y: (good if y[0][1] == x[1][0] else bad) *
                   (good if y[1][1] == x[0][0] else bad) for y in STATES}
            for x in STATES}


def experiment(kernel, x, length):
    table = Counter({(x, (), ()): 1})
    for _ in range(length):
        grown = Counter()
        for (state, h1, h2), mass in table.items():
            for y, prob in kernel[state].items():
                grown[y, h1+(y[0],), h2+(y[1],)] += mass * prob
        table = grown
    return table


def simulation_error(table, seat, retain_source):
    """Resample the responding word conditional on its reference signal."""
    joint, state_signal, word_signal, totals = Counter(), Counter(), Counter(), Counter()
    for (x, h1, h2), mass in table.items():
        security, word = (h1, h2) if seat == 0 else (h2, h1)
        signal = (word[-1], word[-2][0]) if retain_source else word[-1]
        kept = (security[-1], security[-2][0]) if retain_source else security[-1]
        state_signal[x, kept, signal] += mass
        word_signal[signal, word] += mass
        totals[signal] += mass
        joint[x, kept, word] += mass
    words = defaultdict(list)
    for (signal, word), mass in word_signal.items():
        words[signal].append((word, mass))
    distance = 0
    for (x, kept, signal), mass in state_signal.items():
        for word, word_mass in words[signal]:
            simulated = Fraction(mass * word_mass, totals[signal])
            distance += abs(joint[x, kept, word] - simulated)
    return distance / (2 * sum(table.values()))


def check_example(flip):
    kernel = rows(flip)
    rho = 1 - 2*flip
    scale = sum(kernel[STATES[0]].values())
    assert max(Fraction(sum(abs(kernel[x][y] - kernel[z][y]) for y in STATES),
                        2 * scale) for x, z in product(STATES, repeat=2)) == rho
    assert summaries([experiment(kernel, x, 1) for x in STATES])[0] != 'accepted'
    tables = [experiment(kernel, x, 2) for x in STATES]
    status, colors, rounds = summaries(tables)
    assert status == 'accepted' and rounds == 1
    for side in colors:
        mapping = {}
        for (_, word), color in side.items():
            statistic = word[-1], word[-2][0]
            assert mapping.setdefault(statistic, color) == color
        assert len(mapping) == len(set(mapping.values())) == 8
    for table in tables + [experiment(kernel, STATES[0], 3)]:
        for seat in range(2):
            assert simulation_error(table, seat, False) == rho/2
            assert simulation_error(table, seat, True) == 0
    print(f'flip {flip}, row distance {rho}, raw error {rho/2}, enriched error 0, '
          f'colors 8/8 at 16 starts, {rounds} strict refinement round')


def check_rejections():
    # The same private word describes opposite beliefs at two starts,
    # even with the same physical marginal.
    tables = [Counter({((0, b), (b ^ change, 0), (b,)): 1 for b in range(2)})
              for change in range(2)]
    assert summaries(tables)[0] == 'word conflict'
    # Each supported word means the same thing, but state masses differ.
    tables = [Counter({((b, b), (b,), (b,)): 1 + tilt*b for b in range(2)})
              for tilt in range(2)]
    assert summaries(tables)[0] == 'different laws'


if __name__ == '__main__':
    check_rejections()
    for probability in [Fraction(1, 8), Fraction(1, 4), Fraction(2, 5)]:
        check_example(probability)
