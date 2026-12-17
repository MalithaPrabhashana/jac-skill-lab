test "an equal split adds up to the cent, the first shares take the extra cents" {
    assert split_equal(1000, 3) == [334, 333, 333];
    assert split_equal(1000, 1) == [1000];
    assert split_equal(1, 3) == [1, 0, 0];
    assert split_equal(1000000, 7) == [142858, 142857, 142857, 142857, 142857, 142857, 142857];
    assert split_equal(999999, 7) == [142857, 142857, 142857, 142857, 142857, 142857, 142857];
}

test "equal shares differ by at most one cent and always add up" {
    for total in [1, 2, 99, 100, 101, 12345, 987654] {
        for people in [1, 2, 3, 5, 7, 12] {
            parts = split_equal(total, people);
            assert sum(parts) == total;
            assert max(parts) - min(parts) <= 1;
        }
    }
}

test "amounts are read to the cent" {
    assert parse_amount("10.00") == 1000;
    assert parse_amount("12.5") == 1250;
    assert parse_amount("0.05") == 5;
    assert parse_amount("7") == 700;
    assert parse_amount("7.") == 700;
    assert parse_amount(" 3.20 ") == 320;
}

test "amounts that are not money are refused" {
    for text in ["1.005", "abc", "", "-3", "1.2.3", ".5", "0", "0.00", "1e3"] {
        refused = False;
        try {
            parse_amount(text);
        } except ValueError {
            refused = True;
        }
        assert refused, f"accepted {text}";
    }
}

test "amounts are printed with two decimals" {
    assert format_cents(1000) == "10.00";
    assert format_cents(5) == "0.05";
    assert format_cents(-334) == "-3.34";
}

test "an equal split is shared among the sorted names, with the first taking the extra cent" {
    shares = shares_for(1000, ["cy", "ana", "ben"], {});
    assert shares == {"ana": 334, "ben": 333, "cy": 333};
    assert sum(shares.values()) == 1000;
}

test "exact shares must give each sharer an amount that adds up to the total" {
    assert shares_for(1000, [], {"ana": 600, "ben": 400}) == {"ana": 600, "ben": 400};
    refused = False;
    try {
        shares_for(1000, [], {"ana": 600, "ben": 300});
    } except ValueError {
        refused = True;
    }
    assert refused, "shares that do not add up were accepted";
}

test "an expense needs someone to share it" {
    refused = False;
    try {
        shares_for(1000, [], {});
    } except ValueError {
        refused = True;
    }
    assert refused;
}

test "a share must be more than zero" {
    refused = False;
    try {
        shares_for(1000, [], {"ana": 1000, "ben": 0});
    } except ValueError {
        refused = True;
    }
    assert refused;
}

test "one debt is one payment" {
    assert settle({"ana": 1250, "ben": -1250}) == [("ben", "ana", 1250)];
}

test "nothing owed settles with no payments" {
    assert settle({"ana": 0, "ben": 0}) == [];
    assert settle({}) == [];
}

test "two debts to one person are two payments" {
    plan = settle({"ana": 3000, "ben": -1000, "cy": -2000});
    assert len(plan) == 2;
    assert sorted([p[2] for p in plan]) == [1000, 2000];
    for p in plan {
        assert p[1] == "ana";
    }
}

test "a debt split across zero-sum groups is settled in the fewest payments" {
    plan = settle({"ana": 1000, "ben": -1000, "cy": 500, "dee": -500});
    assert len(plan) == 2;
}

test "two zero-sum groups of five people take three payments, not four" {
    plan = settle({"ana": 500, "ben": -200, "cy": -300, "dee": 200, "eve": -200});
    assert len(plan) == 3;
}

test "the plan brings every balance to zero, with payments of more than zero" {
    balances = {"ana": 2000, "ben": -700, "cy": -833, "dee": 1, "eve": -468};
    plan = settle(balances);
    left = dict(balances);
    for (payer, payee, cents) in plan {
        assert cents > 0;
        left[payer] = left[payer] + cents;
        left[payee] = left[payee] - cents;
    }
    assert all([v == 0 for v in left.values()]);
    assert len(plan) <= len(balances) - 1;
}

test "an amount too small to give each sharer a cent is refused" {
    refused = False;
    try {
        shares_for(2, ["ana", "ben", "cy"], {});
    } except ValueError {
        refused = True;
    }
    assert refused;
}
