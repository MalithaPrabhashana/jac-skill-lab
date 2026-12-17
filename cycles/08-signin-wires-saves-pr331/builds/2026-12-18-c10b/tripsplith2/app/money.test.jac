test "parse reads whole and cent amounts" {
    assert parse_cents("12.50") == 1250;
    assert parse_cents("12") == 1200;
    assert parse_cents("0.05") == 5;
    assert parse_cents("7.5") == 750;
    assert parse_cents("12.") == 1200;
}

test "parse refuses what is not an amount" {
    for text in ["1.234", "abc", ".5", "-1", "", "1.2.3", "1e3", " "] {
        refused = False;
        try {
            parse_cents(text);
        } except ValueError {
            refused = True;
        }
        assert refused, f"accepted {text}";
    }
}

test "cents read back as an amount" {
    assert cents_text(1250) == "12.50";
    assert cents_text(5) == "0.05";
    assert cents_text(-1234) == "-12.34";
}

test "ten euros among three is 3.34, 3.33 and 3.33" {
    shares = split_equal(1000, ["cy", "ana", "ben"]);
    assert shares == {"ana": 334, "ben": 333, "cy": 333};
}

test "equal shares add up to the total for any count" {
    for total in [1, 2, 7, 99, 1000, 100001] {
        for n in range(1, 9) {
            users = [f"p{i}" for i in range(n)];
            shares = split_equal(total, users);
            assert sum(shares.values()) == total, f"{total} among {n}";
            assert max(shares.values()) - min(shares.values()) <= 1;
        }
    }
}

test "exact shares must add up to the amount" {
    assert exact_problem(1000, {"ana": 600, "ben": 400}) == "";
    assert exact_problem(1000, {"ana": 600, "ben": 300}) != "";
    assert exact_problem(1000, {}) != "";
}

test "balances always add up to zero" {
    people = ["ana", "ben", "cy"];
    entries = [
        Entry(payer="ana", amount=1000, shares=split_equal(1000, people)),
        Entry(payer="ben", amount=333, shares={"ben": 100, "cy": 233}),
        Entry(payer="cy", amount=7, shares={"ana": 7}),
    ];
    bal = balances(people, entries);
    assert sum(bal.values()) == 0;
}

test "ana owes ben 12.50" {
    bal = balances(
        ["ana", "ben"], [Entry(payer="ben", amount=2500, shares={"ana": 1250, "ben": 1250})]
    );
    assert bal == {"ana": -1250, "ben": 1250};
    transfers = settle(bal);
    assert len(transfers) == 1;
    assert transfers[0].payer == "ana"
        and transfers[0].payee == "ben"
        and transfers[0].cents == 1250;
}

test "settling brings every balance to zero" {
    shapes = [
        {"a": 500, "b": -120, "c": -380, "d": 300, "e": -300},
        {"a": 1, "b": 2, "c": 3, "d": -6},
        {"a": 700, "b": -200, "c": -200, "d": -150, "e": -150, "f": 0},
    ];
    for bal in shapes {
        left = dict(bal);
        for t in settle(bal) {
            left[t.payer] = left[t.payer] + t.cents;
            left[t.payee] = left[t.payee] - t.cents;
        }
        assert [v for v in left.values() if v != 0] == [];
    }
}

test "two debts that cancel in pairs take two payments, not three" {
    bal = {"a": 1000, "b": 1000, "c": -1000, "d": -1000};
    assert len(settle(bal)) == 2;
}

test "a chain of debts settles in one payment" {
    people = ["ana", "ben", "cy"];
    bal = balances(
        people,
        [
            Entry(payer="ben", amount=500, shares={"ana": 500}),
            Entry(payer="cy", amount=500, shares={"ben": 500}),
        ],
    );
    assert bal == {"ana": -500, "ben": 0, "cy": 500};
    transfers = settle(bal);
    assert len(transfers) == 1;
    assert transfers[0].payer == "ana" and transfers[0].payee == "cy" and transfers[0].cents == 500;
}

test "the fewest payments follow the best grouping" {
    bal = {"a": 300, "b": -300, "c": 500, "d": -200, "e": -300};
    assert len(settle(bal)) == 3;
}

test "nothing owed needs no payment" {
    assert settle({"a": 0, "b": 0}) == [];
}
