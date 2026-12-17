test "three people sharing 10.00 owe 3.34, 3.33 and 3.33" {
    assert split_equal(1000, 3) == [334, 333, 333];
}

test "an equal split always adds up to the amount, to the cent" {
    for total in [1, 2, 99, 100, 101, 1000, 3333, 123457, 999999] {
        for n in range(1, 12) {
            parts = split_equal(total, n);
            assert len(parts) == n;
            assert sum(parts) == total;
            assert max(parts) - min(parts) <= 1;
        }
    }
}

test "one cent among three goes to the first" {
    assert split_equal(1, 3) == [1, 0, 0];
}

test "an amount is read exactly, never through a float" {
    assert parse_amount("12.50") == 1250;
    assert parse_amount("12.5") == 1250;
    assert parse_amount("12") == 1200;
    assert parse_amount(" 0.10 ") == 10;
    assert parse_amount(".5") == 50;
    assert parse_amount("12,50") == 1250;
    assert parse_amount("1,234.56") == 123456;
    assert parse_amount("0.29") == 29;
    assert parse_amount("19.99") == 1999;
}

test "an amount with more than two decimals, a sign or letters is refused" {
    refused = 0;
    for bad in ["", ".", "1.234", "-5", "abc", "1e3", "12.5.0", "10000000000"] {
        try {
            parse_amount(bad);
        } except ValueError {
            refused += 1;
        }
    }
    assert refused == 8;
}

test "settled balances need no payment" {
    assert settle_up({}) == [];
    assert settle_up({"ana": 0, "ben": 0}) == [];
}

test "one debtor and one creditor make one payment" {
    assert settle_up({"ana": -1250, "ben": 1250}) == [("ana", "ben", 1250)];
}

test "a pair that cancels is paid directly, where the greedy way takes four payments" {
    balances = {"ana": 500, "ben": 400, "cy": -400, "dee": -300, "eve": -200};
    plan = settle_up(balances);
    assert len(plan) == 3;
    assert ("cy", "ben", 400) in plan;
}

test "the plan brings every balance to zero" {
    balances = {"ana": 3410, "ben": -1205, "cy": -2205, "dee": 1, "eve": -1};
    left = dict(balances);
    for (who, to, cents) in settle_up(balances) {
        assert cents > 0;
        left[who] += cents;
        left[to] -= cents;
    }
    assert all([v == 0 for v in left.values()]);
}

test "the number of payments is the fewest: members less the most groups that settle among "
    "themselves" {
    balances = {"a": 100, "b": -100, "c": 250, "d": -50, "e": -200, "f": 70, "g": -30, "h": -40};
    plan = settle_up(balances);
    assert len(plan) == 5;
}

test "balances that do not add up to zero are refused" {
    refused = False;
    try {
        settle_up({"ana": 1});
    } except ValueError {
        refused = True;
    }
    assert refused;
}
