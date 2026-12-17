import itertools;
import random;

def fewest_payments(balances: list[int]) -> int {
    owing = [b for b in balances if b != 0];
    return len(owing) - most_zero_groups(owing);
}

def most_zero_groups(values: list[int]) -> int {
    if not values {
        return 0;
    }
    (first, rest) = (values[0], values[1:]);
    most = 0;
    for size in range(len(rest) + 1) {
        for picked in itertools.combinations(range(len(rest)), size) {
            if first + sum([rest[i] for i in picked]) == 0 {
                others = [rest[i] for i in range(len(rest)) if i not in picked];
                most = max(most, 1 + most_zero_groups(others));
            }
        }
    }
    return most;
}

test "amounts are read to the cent" {
    assert parse_cents("12.50") == 1250;
    assert parse_cents("12.5") == 1250;
    assert parse_cents(" 7 ") == 700;
    assert parse_cents("0.05") == 5;
    assert parse_cents(".75") == 75;
    assert parse_cents("3,20") == 320;
    for bad in ["", "abc", "1.234", "-5", "1.2.3", "12e3", ".", "1 000"] {
        assert parse_cents(bad) is None, f"read '{bad}' as an amount";
    }
}

test "amounts are shown with two decimals" {
    assert show_cents(1250) == "12.50";
    assert show_cents(5) == "0.05";
    assert show_cents(0) == "0.00";
    assert show_cents(-3410) == "-34.10";
    assert show_cents(100000) == "1000.00";
}

test "three people sharing 10.00 owe 3.34, 3.33 and 3.33" {
    assert split_equal(1000, 3) == [334, 333, 333];
}

test "an equal split always adds up to the amount, to the cent" {
    for total in [1, 2, 99, 100, 101, 999, 1000, 1001, 12345, 99999] {
        for count in range(1, 12) {
            shares = split_equal(total, count);
            assert sum(shares) == total, f"{total} over {count}";
            assert max(shares) - min(shares) <= 1, f"{total} over {count}: {shares}";
            assert len(shares) == count;
        }
    }
}

test "balances made from expenses add up to zero" {
    rng = random.Random(7);
    for _ in range(200) {
        people = rng.randint(2, 7);
        balances = [0] * people;
        for _ in range(rng.randint(1, 10)) {
            total = rng.randint(1, 50000);
            payer = rng.randrange(people);
            sharers = sorted(rng.sample(range(people), rng.randint(1, people)));
            balances[payer] += total;
            for (who, cents) in zip(sharers, split_equal(total, len(sharers))) {
                balances[who] -= cents;
            }
        }
        assert sum(balances) == 0;
    }
}

test "settling up brings every balance to zero" {
    balances = [1250, -500, -750];
    debts = settle(balances);
    after = list(balances);
    for d in debts {
        assert d.cents > 0;
        after[d.debtor] += d.cents;
        after[d.creditor] -= d.cents;
    }
    assert after == [0, 0, 0];
    assert [(d.debtor, d.creditor, d.cents) for d in debts] == [(2, 0, 750), (1, 0, 500)];
}

test "nothing to settle when every balance is zero" {
    assert settle([0, 0, 0]) == [];
    assert settle([]) == [];
}

test "settling up finds members who cancel out, where matching the largest amounts takes a payment "
    "more" {
    balances = [800, -200, -700, -800, 900];
    debts = settle(balances);
    assert len(debts) == 3, str([(d.debtor, d.creditor, d.cents) for d in debts]);
    assert sorted([(d.debtor, d.creditor, d.cents) for d in debts]) == [
        (1, 4, 200),
        (2, 4, 700),
        (3, 0, 800),
    ];
}

test "settling up uses the fewest payments" {
    rng = random.Random(11);
    for _ in range(150) {
        people = rng.randint(2, 8);
        balances = [rng.randint(-20, 20) * 50 for _ in range(people - 1)];
        balances.append(-sum(balances));
        debts = settle(balances);
        after = list(balances);
        for d in debts {
            after[d.debtor] += d.cents;
            after[d.creditor] -= d.cents;
            assert balances[d.debtor] < 0 and balances[d.creditor] > 0;
        }
        assert after == [0] * people;
        assert len(debts) == fewest_payments(balances), f"{balances}: {len(debts)} payments";
    }
}

test "balances that don't add up to zero are refused" {
    try {
        settle([100, -50]);
        assert False, "settled balances that don't add up";
    } except ValueError {}
}
