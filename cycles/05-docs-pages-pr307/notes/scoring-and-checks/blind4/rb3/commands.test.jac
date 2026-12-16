def kept_by_hand {
    add_receipt(
        "Greenleaf Market",
        "2026-05-03",
        [
            Bought(thing="Milk 1L", category=Category.FOOD, qty=2.0, price=119, amount=238),
            Bought(thing="Orange juice", category=Category.DRINK, qty=1.0, price=299, amount=299),
        ],
    );
    add_receipt(
        "Corner Store 24",
        "2026-06-11",
        [Bought(thing="Milk 1L", category=Category.FOOD, qty=1.0, price=145, amount=145)],
    );
}

test "the lists say there is nothing yet" {
    assert show_shops()[0].startswith("No shops yet");
    assert show_receipts()[0].startswith("No receipts yet");
    assert show_receipts("2026-05") == ["No receipts in 2026-05."];
    assert show_spent() == ["Nothing spent: no receipts."];
}

test "shops and receipts are listed with their totals" {
    kept_by_hand();
    assert show_shops() == [
        "Corner Store 24     1 receipt        1.45",
        "Greenleaf Market    1 receipt        5.37",
    ];
    assert show_receipts() == [
        "#1    2026-05-03  Greenleaf Market    2 lines       5.37",
        "#2    2026-06-11  Corner Store 24     1 line        1.45",
    ];
}

test "spent says the total, or splits it" {
    kept_by_hand();
    assert show_spent() == ["Spent 6.82, on 2 receipts."];
    assert show_spent("2026-06") == ["Spent 1.45 in 2026-06, on 1 receipt."];
    assert show_spent("", "category") == [
        "food        3.83",
        "drink       2.99",
        "total       6.82  (2 receipts)",
    ];
}

test "where gives each shop's lowest and highest price" {
    kept_by_hand();
    assert show_where("milk 1l") == [
        "Milk 1L (food)",
        "  Greenleaf Market  1.19  (once)",
        "  Corner Store 24   1.45  (once)",
    ];
}

test "a wrong name is refused" {
    kept_by_hand();
    for bad in [
        lambda { show_where("caviar"); },
        lambda { do_delete(7); },
        lambda { show_receipt(7); },
        lambda { receipt_num("first"); },
    ] {
        try {
            bad();
            assert False, "not refused";
        } except Refused {}
    }
    assert receipt_num("#2") == 2;
}

test "delete says what went with the receipt" {
    kept_by_hand();
    assert do_delete(1) == [
        "Deleted receipt #1 from Greenleaf Market.",
        "Greenleaf Market is gone too: no other receipt is from it.",
        "Gone with it, as no other receipt has them: Orange juice.",
    ];
}
