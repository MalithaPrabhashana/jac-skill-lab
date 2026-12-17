test "three people sharing 10.00 owe 3.34, 3.33 and 3.33" {
    assert split_equal(1000, 3) == [334, 333, 333];
    assert sum(split_equal(1000, 3)) == 1000;
}

test "equal shares never differ by more than a cent and always add up" {
    for total in range(0, 301) {
        for count in range(1, 8) {
            parts = split_equal(total, count);
            assert len(parts) == count;
            assert sum(parts) == total;
            assert max(parts) - min(parts) <= 1;
        }
    }
}

test "exact shares must add up to the amount and none may be negative" {
    assert split_exact_ok(1000, [400, 600]);
    assert not split_exact_ok(1000, [400, 500]);
    assert not split_exact_ok(1000, [1100, -100]);
}

test "amounts are read to the cent" {
    assert parse_cents("12.5") == 1250;
    assert parse_cents("12.50") == 1250;
    assert parse_cents("12,50") == 1250;
    assert parse_cents("7") == 700;
    assert parse_cents(" 0.05 ") == 5;
}

test "amounts that are not exact cents, or not positive, are refused" {
    for bad in ["1.239", "abc", "", "0", "-3", "1.2.3", "0.00", "1,000.50"] {
        refused = False;
        try {
            parse_cents(bad);
        } except ValueError {
            refused = True;
        }
        assert refused, f"accepted {bad}";
    }
}

test "amounts print with two decimals" {
    assert fmt_cents(1250) == "12.50";
    assert fmt_cents(5) == "0.05";
    assert fmt_cents(-334) == "-3.34";
    assert fmt_cents(100000) == "1000.00";
}

test "balances that cancel need no payment" {
    assert settle_plan([0, 0]) == [];
}

test "one debt is one payment" {
    plan = settle_plan([1250, -1250]);
    assert len(plan) == 1;
    assert plan[0].payer == 1 and plan[0].payee == 0 and plan[0].cents == 1250;
}

test "the fewest payments: two debts that cancel in pairs take two, not three" {
    plan = settle_plan([200, 100, -100, -200]);
    assert len(plan) == 2;
}

test "a settle plan brings every balance to zero and the balances add up to zero" {
    cases = [
        [[500, -500, 300, -300], 2],
        [[1000, -400, -350, -250], 3],
        [[300, 300, 300, -450, -450], 4],
        [[1, 2, 3, -6], 3],
    ];
    for scenario in cases {
        balances: list[int] = scenario[0];
        assert sum(balances) == 0;
        plan = settle_plan(balances);
        left = list(balances);
        for t in plan {
            left[t.payer] += t.cents;
            left[t.payee] -= t.cents;
        }
        assert all(v == 0 for v in left);
        assert len(plan) == scenario[1], f"{balances} took {len(plan)} payments";
    }
}
