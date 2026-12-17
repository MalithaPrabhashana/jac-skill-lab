test "amounts are read to the cent" {
    assert parse_cents("12") == 1200;
    assert parse_cents("12.5") == 1250;
    assert parse_cents("12.50") == 1250;
    assert parse_cents("0.05") == 5;
    assert parse_cents(" 3.1 ") == 310;
}

test "text that is not money is refused" {
    for bad in ["", ".50", "1.005", "-1", "abc", "1,50", "1e3"] {
        try {
            parse_cents(bad);
            assert False, f"accepted {bad}";
        } except ValueError {}
    }
}

test "amounts are written with two places" {
    assert format_cents(1250) == "12.50";
    assert format_cents(5) == "0.05";
    assert format_cents(-2410) == "-24.10";
}

test "10.00 shared three ways is 3.34, 3.33 and 3.33" {
    assert split_equal(1000, 3) == [334, 333, 333];
}

test "equal shares always add up to the amount, to the cent" {
    for total in [1, 7, 99, 1000, 123457] {
        for n in range(1, 9) {
            parts = split_equal(total, n);
            assert len(parts) == n;
            assert sum(parts) == total;
            assert max(parts) - min(parts) <= 1;
        }
    }
}

test "equal shares among chosen people only" {
    shares = plan_shares(1000, "equal", ["ben", "ana"], {}, ["ana", "ben", "cy"]);
    assert [s.user for s in shares] == ["ana", "ben"];
    assert [s.cents for s in shares] == [500, 500];
}

test "exact shares are kept as typed, and must add up to the amount" {
    shares = plan_shares(
        1000, "exact", [], {"ana": "6.00", "ben": "4.00", "cy": ""}, ["ana", "ben", "cy"]
    );
    assert [s.user for s in shares] == ["ana", "ben"];
    assert [s.cents for s in shares] == [600, 400];
    try {
        plan_shares(1000, "exact", [], {"ana": "6.00", "ben": "3.00"}, ["ana", "ben"]);
        assert False, "shares that do not add up were accepted";
    } except ValueError as e {
        assert "add to 9.00" in str(e);
    }
}

test "a person outside the trip cannot be given a share" {
    try {
        plan_shares(1000, "equal", ["dan"], {}, ["ana", "ben"]);
        assert False, "a stranger was given a share";
    } except ValueError {}
}

test "an exact share of nothing is refused" {
    try {
        plan_shares(1000, "exact", [], {"ana": "10.00", "ben": "0"}, ["ana", "ben"]);
        assert False, "a zero share was accepted";
    } except ValueError {}
}

test "an expense moves its amount to the payer and its shares to the people it is for" {
    rows = books(
        ["ana", "ben", "cy"],
        [
            Line(
                payer="ana",
                cents=1000,
                users=["ana", "ben", "cy"],
                amounts=[334, 333, 333],
                payment=False,
            ),
        ],
    );
    assert [r.balance for r in rows] == [666, -333, -333];
    assert [r.paid for r in rows] == [1000, 0, 0];
    assert [r.owes for r in rows] == [334, 333, 333];
}

test "balances always add up to zero" {
    s = 7;
    for round in range(200) {
        s = (s * 1103515245 + 12345) % 2147483648;
        n = 2 + s % 5;
        members = [f"p{i}" for i in range(n)];
        lines: list[Line] = [];
        for k in range(1 + s % 4) {
            s = (s * 1103515245 + 12345) % 2147483648;
            total = 1 + s % 100000;
            shares = plan_shares(total, "equal", members[:1 + k % n], {}, members);
            lines.append(
                Line(
                    payer=members[k % n],
                    cents=total,
                    users=[x.user for x in shares],
                    amounts=[x.cents for x in shares],
                    payment=False,
                ),
            );
        }
        rows = books(members, lines);
        assert sum([r.balance for r in rows]) == 0, f"round {round}";
    }
}

test "a chain of three settles with two payments" {
    plan = fewest_payments(["ana", "ben", "cy"], [10, -5, -5]);
    assert len(plan) == 2;
    assert sum([t.cents for t in plan]) == 10;
}

test "two pairs that cancel out settle with two payments, not three" {
    plan = fewest_payments(["ana", "ben", "cy", "dan"], [10, -10, 5, -5]);
    assert len(plan) == 2;
}

test "a settle-up plan brings every balance to zero and never pays an empty amount" {
    users = ["ana", "ben", "cy", "dan", "eve"];
    balances = [1200, -500, -700, 250, -250];
    plan = fewest_payments(users, balances);
    left = list(balances);
    for t in plan {
        assert t.cents > 0;
        left[users.index(t.payer)] += t.cents;
        left[users.index(t.payee)] -= t.cents;
    }
    assert left == [0, 0, 0, 0, 0];
}

test "nobody to settle means no payments" {
    assert fewest_payments(["ana", "ben"], [0, 0]) == [];
}

test "balances that do not add up to zero are refused" {
    try {
        fewest_payments(["ana", "ben"], [5, -4]);
        assert False, "unbalanced books were settled";
    } except ValueError {}
}

test "the fewest payments match an exhaustive count of zero-sum groups" {
    s = 99;
    for round in range(300) {
        s = (s * 1103515245 + 12345) % 2147483648;
        n = 2 + s % 6;
        balances: list[int] = [];
        total = 0;
        for i in range(n - 1) {
            s = (s * 1103515245 + 12345) % 2147483648;
            v = (s % 41) - 20;
            balances.append(v);
            total += v;
        }
        balances.append(-total);
        users = [f"p{i}" for i in range(n)];
        plan = fewest_payments(users, balances);
        nz = [b for b in balances if b != 0];
        n = len(nz);
        full = (1 << n) - 1;
        groups = [0] * (full + 1);
        for mask in range(1, full + 1) {
            sum_here = 0;
            low = -1;
            for i in range(n) {
                if ((mask >> i) & 1) == 1 {
                    sum_here += nz[i];
                    if low < 0 {
                        low = i;
                    }
                }
            }
            best_split = 0;
            sub = mask;
            while sub > 0 {
                if ((sub >> low) & 1) == 1 {
                    zero = 0;
                    for i in range(n) {
                        if ((sub >> i) & 1) == 1 {
                            zero += nz[i];
                        }
                    }
                    if zero == 0 and groups[mask ^ sub] + 1 > best_split {
                        best_split = groups[mask ^ sub] + 1;
                    }
                }
                sub = (sub - 1) & mask;
            }
            groups[mask] = best_split;
        }
        expected = n - groups[full];
        assert len(plan) == expected, f"round {round}: {len(plan)} payments, fewest is {expected}";
    }
}
