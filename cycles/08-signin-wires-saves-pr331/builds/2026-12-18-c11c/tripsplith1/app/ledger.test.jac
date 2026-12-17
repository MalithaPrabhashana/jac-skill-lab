def refused_amount(text: str) -> bool {
    try {
        parse_cents(text);
    } except ValueError {
        return True;
    }
    return False;
}

def refused_plan(
    total: int, split: str, payer: str, members: list[str], lines: list[ShareLine]
) -> bool {
    try {
        plan_shares(total, split, payer, members, lines);
    } except ValueError {
        return True;
    }
    return False;
}

test "amounts are read to the cent" {
    assert parse_cents("12.50") == 1250;
    assert parse_cents("7") == 700;
    assert parse_cents("0.05") == 5;
    assert parse_cents("3.1") == 310;
    assert parse_cents(" 4.00 ") == 400;
}

test "text that is not an amount of money is refused" {
    for text in ["1.234", "-3", "abc", "", "12.", ".5", "1.2.3"] {
        assert refused_amount(text), text;
    }
}

test "three people sharing 10.00 owe 3.34, 3.33 and 3.33" {
    assert split_equal(1000, ["cy", "ana", "ben"]) == {"ana": 334, "ben": 333, "cy": 333};
}

test "an equal split always adds up to the amount, to the cent" {
    for total in range(0, 200) {
        for n in range(1, 8) {
            shares = split_equal(total, [f"p{i}" for i in range(n)]);
            assert sum(shares.values()) == total;
            assert max(shares.values()) - min(shares.values()) <= 1;
        }
    }
}

test "exact shares are kept as given when they add up to the amount" {
    lines = [
        ShareLine(user="ana", included=True, amount="6.00"),
        ShareLine(user="ben", included=True, amount="4.00"),
        ShareLine(user="cy", included=False, amount="9.00"),
    ];
    assert plan_shares(1000, "exact", "ana", ["ana", "ben", "cy"], lines) == {
        "ana": 600,
        "ben": 400,
    };
}

test "exact shares that do not add up to the amount are refused" {
    lines = [
        ShareLine(user="ana", included=True, amount="6.00"),
        ShareLine(user="ben", included=True, amount="3.99"),
    ];
    assert refused_plan(1000, "exact", "ana", ["ana", "ben"], lines);
}

test "a payer or a sharer outside the trip is refused, and so is a zero amount" {
    lines = [ShareLine(user="ana", included=True)];
    assert refused_plan(1000, "equal", "dee", ["ana"], lines);
    assert refused_plan(1000, "equal", "ana", ["ana"], [ShareLine(user="zed", included=True)]);
    assert refused_plan(0, "equal", "ana", ["ana"], lines);
}

test "balances add up to zero, and show what each person is owed or owes" {
    charges = [Charge(payer="ana", cents=3000, shares={"ana": 1000, "ben": 1000, "cy": 1000})];
    bal = balances(charges, ["ana", "ben", "cy"]);
    assert bal == {"ana": 2000, "ben": -1000, "cy": -1000};
}

test "balances of many expenses with odd amounts still add up to zero" {
    charges = [
        Charge(payer="ana", cents=1001, shares=split_equal(1001, ["ana", "ben", "cy"])),
        Charge(payer="cy", cents=7, shares=split_equal(7, ["ben", "cy"])),
        Charge(payer="ben", cents=99999, shares=split_equal(99999, ["ana", "ben", "cy", "dee"])),
    ];
    bal = balances(charges, ["ana", "ben", "cy", "dee"]);
    assert sum(bal.values()) == 0;
}

test "show_cents writes two decimals, and a minus sign for a debt" {
    assert show_cents(-1234) == "-12.34";
    assert show_cents(5) == "0.05";
}

test "one debt of 12.50 is settled by one payment from the debtor" {
    steps = settle({"ana": -1250, "ben": 1250});
    assert len(steps) == 1;
    assert steps[0].payer == "ana";
    assert steps[0].payee == "ben";
    assert steps[0].cents == 1250;
}

test "the fewest payments: two pairs that owe each other in full take two, not three" {
    steps = settle({"ana": 1000, "ben": 1000, "cy": -1000, "dee": -1000});
    assert len(steps) == 2;
}

test "settling clears every balance, in the fewest payments, for many small groups" {
    seed = 7;
    for round in range(200) {
        n = 2 + round % 6;
        bal: dict[str, int] = {};
        total = 0;
        for i in range(n) {
            seed = (seed * 1103515245 + 12345) % 2147483648;
            v = seed % 4001 - 2000;
            bal[f"p{i}"] = v;
            total += v;
        }
        bal["p0"] = bal["p0"] - total;
        steps = settle(bal);
        for s in steps {
            assert s.cents > 0;
        }
        left = apply_steps(bal, steps);
        for k in left.keys() {
            assert left[k] == 0, k;
        }
        assert len(steps) == fewest_by_partition(bal);
    }
}

def apply_steps(bal: dict[str, int], steps: list[Suggestion]) -> dict[str, int] {
    left: dict[str, int] = {k: bal[k] for k in bal.keys()};
    for s in steps {
        left[s.payer] = left[s.payer] + s.cents;
        left[s.payee] = left[s.payee] - s.cents;
    }
    return left;
}

def fewest_by_partition(bal: dict[str, int]) -> int {
    names = sorted([n for n in bal.keys() if bal[n] != 0]);
    k = len(names);
    size = 1 << k;
    sums: list[int] = [0] * size;
    best: list[int] = [0] * size;
    for mask in range(1, size) {
        low = mask & (-mask);
        sums[mask] = sums[mask ^ low] + bal[names[low.bit_length() - 1]];
        rest = mask ^ low;
        top = -1;
        sub = rest;
        while True {
            block = sub | low;
            cand = best[mask ^ block] + (1 if sums[block] == 0 else 0);
            if cand > top {
                top = cand;
            }
            if sub == 0 {
                break;
            }
            sub = (sub - 1) & rest;
        }
        best[mask] = top;
    }
    return k - best[size - 1];
}
