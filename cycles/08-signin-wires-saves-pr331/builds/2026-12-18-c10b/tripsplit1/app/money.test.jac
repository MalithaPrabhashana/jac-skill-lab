import random;

def most_zero_groups(amounts: list[int]) -> int {
    if not amounts {
        return 0;
    }
    first = amounts[0];
    rest = amounts[1:];
    best = 0;
    for mask in range(1 << len(rest)) {
        total = first;
        others: list[int] = [];
        for (i, a) in enumerate(rest) {
            if mask & (1 << i) {
                total += a;
            } else {
                others.append(a);
            }
        }
        if total == 0 {
            best = max(best, 1 + most_zero_groups(others));
        }
    }
    return best;
}

def fewest_possible(balances: dict[str, int]) -> int {
    nonzero = [v for v in balances.values() if v != 0];
    return len(nonzero) - most_zero_groups(nonzero);
}

def after(balances: dict[str, int], moves: list[Move]) -> dict[str, int] {
    left = dict(balances);
    for m in moves {
        left[m.payer] = left[m.payer] + m.cents;
        left[m.payee] = left[m.payee] - m.cents;
    }
    return left;
}

test "amounts are read to the cent" {
    assert parse_cents("12.50") == 1250;
    assert parse_cents("12.5") == 1250;
    assert parse_cents("12") == 1200;
    assert parse_cents(" 0.07 ") == 7;
    assert parse_cents("3,99") == 399;
    assert parse_cents(".5") == 50;
}

test "amounts that are not money are refused" {
    for bad in ["", "abc", "1.234", "-5", "1.2.3", "12.", "1e3", "١٢"] {
        try {
            parse_cents(bad);
            assert False, f"accepted {bad!r}";
        } except ValueError {}
    }
}

test "cents are shown with two places" {
    assert show_cents(1250) == "12.50";
    assert show_cents(7) == "0.07";
    assert show_cents(0) == "0.00";
    assert show_cents(-3410) == "-34.10";
}

test "three people sharing 10.00 owe 3.34, 3.33 and 3.33" {
    assert equal_split(1000, 3) == [334, 333, 333];
}

test "an equal split always adds up to the amount and differs by at most a cent" {
    for total in range(0, 2001, 7) {
        for count in range(1, 9) {
            parts = equal_split(total, count);
            assert len(parts) == count;
            assert sum(parts) == total, f"{total} over {count}";
            assert max(parts) - min(parts) <= 1;
        }
    }
}

test "one debt is settled by one payment" {
    moves = settle({"ana": -1250, "ben": 1250});
    assert len(moves) == 1;
    assert (moves[0].payer, moves[0].payee, moves[0].cents) == ("ana", "ben", 1250);
}

test "nothing to settle when every balance is zero" {
    assert settle({"ana": 0, "ben": 0}) == [];
    assert settle({}) == [];
}

test "pairs that cancel are settled apart, in the fewest payments" {
    balances = {"a": 500, "b": -300, "c": -200, "d": 700, "e": -700};
    moves = settle(balances);
    assert len(moves) == 3, str(moves);
    assert all([v == 0 for v in after(balances, moves).values()]);
}

test "balances that do not add up to zero are refused" {
    try {
        settle({"a": 100, "b": -99});
        assert False, "settled an unbalanced trip";
    } except ValueError {}
}

test "settle up brings every balance to zero in the fewest payments" {
    rng = random.Random(7);
    for round in range(300) {
        n = rng.randint(2, 7);
        values = [
            rng.choice([-1, 1]) * rng.randint(0, 40) * rng.choice([1, 5, 25, 100])
            for _ in range(n - 1)
        ];
        values.append(-sum(values));
        balances = {f"p{i}": v for (i, v) in enumerate(values)};
        moves = settle(balances);
        assert all([v == 0 for v in after(balances, moves).values()]), f"round {round}";
        assert all([m.cents > 0 for m in moves]);
        assert len(moves)
            == fewest_possible(balances), f"round {round}: {balances} gave {len(moves)}";
    }
}
