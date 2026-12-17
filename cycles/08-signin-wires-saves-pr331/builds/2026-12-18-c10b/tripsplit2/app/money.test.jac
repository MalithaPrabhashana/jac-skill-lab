import random;

def apply_moves(balances: dict[str, int], moves: list[Move]) -> dict[str, int] {
    left = dict(balances);
    for m in moves {
        assert m.cents > 0, f"a payment of {m.cents}";
        assert m.payer != m.payee;
        left[m.payer] = left[m.payer] + m.cents;
        left[m.payee] = left[m.payee] - m.cents;
    }
    return left;
}

def most_zero_groups(vals: list[int]) -> int {
    if len(vals) == 0 {
        return 0;
    }
    first = vals[0];
    rest = vals[1:];
    top = -1;
    for mask in range(1 << len(rest)) {
        total = first;
        others: list[int] = [];
        for i in range(len(rest)) {
            if (mask & (1 << i)) != 0 {
                total += rest[i];
            } else {
                others.append(rest[i]);
            }
        }
        if total == 0 {
            got = 1 + most_zero_groups(others);
            if got > top {
                top = got;
            }
        }
    }
    return top;
}

test "three people sharing 10.00 owe 3.34, 3.33 and 3.33" {
    assert split_equal(1000, 3) == [334, 333, 333];
    assert [fmt_cents(c) for c in split_equal(1000, 3)] == ["3.34", "3.33", "3.33"];
}

test "equal shares always add up to the amount, within a cent of each other" {
    rng = random.Random(7);
    for _ in range(500) {
        total = rng.randint(1, 1000000);
        count = rng.randint(1, 12);
        shares = split_equal(total, count);
        assert len(shares) == count;
        assert sum(shares) == total, f"{total} split {count} ways gave {shares}";
        assert max(shares) - min(shares) <= 1;
    }
}

test "an expense shared by nobody is refused" {
    try {
        split_equal(1000, 0);
        assert False, "no error";
    } except ValueError {}
}

test "amounts are read to the cent" {
    assert parse_cents("12.50") == 1250;
    assert parse_cents("12.5") == 1250;
    assert parse_cents("12") == 1200;
    assert parse_cents(" 0.07 ") == 7;
    assert parse_cents(".5") == 50;
    assert parse_cents("1,234.56") == 123456;
    assert parse_cents("3.") == 300;
}

test "text that is no amount, or finer than a cent, is refused" {
    for bad in ["", "abc", "1.234", "-5", "1.2.3", "1e3", "12,5x", " . "] {
        try {
            parse_cents(bad);
            assert False, f"'{bad}' was taken";
        } except ValueError {}
    }
}

test "amounts are written with two decimals and a sign" {
    assert fmt_cents(1250) == "12.50";
    assert fmt_cents(7) == "0.07";
    assert fmt_cents(0) == "0.00";
    assert fmt_cents(-341) == "-3.41";
    assert fmt_cents(-3410) == "-34.10";
}

test "one debt is settled by one payment" {
    moves = settle({"ana": -1250, "ben": 1250, "cy": 0});
    assert len(moves) == 1;
    assert moves[0].payer == "ana" and moves[0].payee == "ben" and moves[0].cents == 1250;
}

test "settled balances need no payment" {
    assert settle({"ana": 0, "ben": 0}) == [];
    assert settle({}) == [];
}

test "pairs that cancel are settled apart, in the fewest payments" {
    balances = {"a": -700, "b": -300, "c": 500, "d": 300, "e": 200};
    moves = settle(balances);
    assert all([v == 0 for v in apply_moves(balances, moves).values()]);
    assert len(moves) == 3, f"{len(moves)} payments";
}

test "settle up brings every balance to zero in the fewest payments" {
    rng = random.Random(11);
    for _ in range(300) {
        n = rng.randint(2, 7);
        names = [f"p{i}" for i in range(n)];
        balances: dict[str, int] = {};
        total = 0;
        for name in names[:-1] {
            v = rng.randint(-6, 6) * rng.choice([1, 100, 125]);
            balances[name] = v;
            total += v;
        }
        balances[names[-1]] = -total;
        moves = settle(balances);
        assert all([
            v == 0
            for v in apply_moves(balances, moves).values()
        ]), f"{balances} -> {moves}";
        nonzero = [v for v in balances.values() if v != 0];
        fewest = len(nonzero) - most_zero_groups(nonzero);
        assert len(moves) == fewest, f"{balances}: {len(moves)} payments, fewest is {fewest}";
    }
}

test "large trips are still settled exactly" {
    rng = random.Random(3);
    balances: dict[str, int] = {};
    total = 0;
    for i in range(20) {
        v = rng.randint(-50000, 50000);
        balances[f"m{i}"] = v;
        total += v;
    }
    balances["last"] = -total;
    moves = settle(balances);
    assert all([v == 0 for v in apply_moves(balances, moves).values()]);
    assert len(moves) <= 20;
}
