import random;

test "three people sharing 10.00 owe 3.34, 3.33 and 3.33" {
    assert split_equal(1000, 3) == [334, 333, 333];
}

test "an equal split always adds up to the amount, to the cent" {
    for total in [1, 2, 99, 100, 101, 1000, 1001, 12345, 99999] {
        for ways in range(1, 12) {
            parts = split_equal(total, ways);
            assert len(parts) == ways;
            assert sum(parts) == total, f"{total} in {ways}";
            assert max(parts) - min(parts) <= 1, f"{total} in {ways}: {parts}";
            assert parts == sorted(parts, reverse=True);
        }
    }
}

test "an equal split needs someone to share it" {
    try {
        split_equal(1000, 0);
        assert False, "split among no one";
    } except ValueError {}
}

test "exact shares must add up to the amount" {
    check_shares(1000, [500, 250, 250]);
    for parts in [[500, 250, 249], [500, 250, 251], [], [1000, 0], [1100, -100]] {
        try {
            check_shares(1000, parts);
            assert False, f"{parts} was taken";
        } except ValueError {}
    }
}

test "an exact share that misses says by how much" {
    try {
        check_shares(1000, [500, 250, 240]);
    } except ValueError as e {
        assert "0.10 is left to share" in str(e), str(e);
    }
}

test "amounts read and write to the cent" {
    assert parse_cents("12.50") == 1250;
    assert parse_cents("12.5") == 1250;
    assert parse_cents("12") == 1200;
    assert parse_cents(" 0.07 ") == 7;
    assert parse_cents(".5") == 50;
    assert parse_cents("1,234.56") == 123456;
    assert fmt_cents(1250) == "12.50";
    assert fmt_cents(7) == "0.07";
    assert fmt_cents(-3410) == "-34.10";
    assert fmt_cents(0) == "0.00";
    for c in [0, 1, 9, 10, 99, 100, 101, 123456] {
        assert parse_cents(fmt_cents(c)) == c;
    }
}

test "an amount with more than two decimals or no number is refused" {
    for bad in ["", "abc", "1.234", "-5", "1.2.3", "1e3", "12.", "1234567890"] {
        try {
            parse_cents(bad);
            assert False, f"{bad!r} was taken";
        } except ValueError {}
    }
    assert cents_or("x", -1) == -1;
}

def applied(balances: list[int], payments: list[tuple[int, int, int]]) -> list[int] {
    after = list(balances);
    for (payer, payee, amount) in payments {
        assert amount > 0;
        assert payer != payee;
        after[payer] += amount;
        after[payee] -= amount;
    }
    return after;
}

def most_zero_groups(amounts: list[int]) -> int {
    if not amounts {
        return 0;
    }
    first = amounts[0];
    rest = amounts[1:];
    best = 0;
    for mask in range(1 << len(rest)) {
        picked = [rest[k] for k in range(len(rest)) if mask & (1 << k)];
        if first + sum(picked) == 0 {
            others = [rest[k] for k in range(len(rest)) if not mask & (1 << k)];
            got = 1 + most_zero_groups(others);
            if got > best {
                best = got;
            }
        }
    }
    return best;
}

test "settling up brings every balance to zero" {
    for balances in [
        [1250, -1250],
        [3000, -1000, -2000],
        [666, -333, -333],
        [0, 0, 0],
        [500, 0, -500],
    ] {
        assert applied(balances, settle(balances)) == [0] * len(balances), str(balances);
    }
}

test "the one who owes pays the one who is owed" {
    assert settle([-1250, 1250]) == [(0, 1, 1250)];
    assert settle([0, 0]) == [];
}

test "settling up takes the fewest payments where a greedy match does not" {
    balances = [400, 300, -200, -200, -300];
    payments = settle(balances);
    assert applied(balances, payments) == [0, 0, 0, 0, 0];
    assert len(payments) == 3, str(payments);
    assert (4, 1, 300) in payments;
}

test "settling up takes the fewest payments, against an exhaustive search" {
    rng = random.Random(11);
    for round in range(300) {
        n = rng.randint(2, 7);
        balances = [
            rng.choice([-3, -2, -1, 1, 2, 3, 0]) * rng.choice([100, 250, 1000])
            for i in range(n - 1)
        ];
        balances.append(-sum(balances));
        payments = settle(balances);
        assert applied(balances, payments) == [0] * n, str(balances);
        open = [b for b in balances if b != 0];
        assert len(payments) == len(open) - most_zero_groups(open), f"{balances}: {payments}";
    }
}

test "balances that do not add up to zero cannot be settled" {
    try {
        settle([100, -99]);
        assert False, "settled what does not add up";
    } except ValueError {}
}

test "many people still settle, each payment closing at least one balance" {
    balances = [((i * 37) % 23 - 11) * 100 for i in range(30)];
    balances[0] -= sum(balances);
    payments = settle(balances);
    assert applied(balances, payments) == [0] * 30;
    assert len(payments) <= len([b for b in balances if b != 0]) - 1;
}
