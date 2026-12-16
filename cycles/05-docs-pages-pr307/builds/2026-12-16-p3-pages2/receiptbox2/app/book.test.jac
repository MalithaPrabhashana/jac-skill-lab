def line(thing: str, category: Category, qty: float, price: int) -> Bought {
    return Bought(
        thing=thing, category=category, qty=qty, price=price, amount=int(round(qty * price))
    );
}

def three_receipts {
    add_receipt(
        "Greenleaf Market",
        "2026-05-03",
        [
            line("Milk 1L", Category.FOOD, 2.0, 119),
            line("Bread", Category.FOOD, 1.0, 240),
            line("Dish soap", Category.HOUSEHOLD, 1.0, 275),
            line("Orange juice", Category.DRINK, 1.0, 299),
        ],
    );
    add_receipt(
        "Corner Store 24",
        "2026-05-11",
        [
            line("Milk 1L", Category.FOOD, 1.0, 145),
            line("Cola 2L", Category.DRINK, 2.0, 189),
            line("Paper towels", Category.HOUSEHOLD, 1.0, 420),
        ],
    );
    add_receipt(
        "GREENLEAF  market",
        "2026-06-01",
        [line("milk 1l", Category.FOOD, 1.0, 125), line("Coffee beans", Category.DRINK, 1.0, 899)],
    );
}

test "receipts are numbered in the order they are added" {
    three_receipts();
    assert [r.receipt for r in receipt_rows()] == [1, 2, 3];
    assert [r.total for r in receipt_rows()] == [10.52, 9.43, 10.24];
    assert [r.receipt for r in receipt_rows("2026-05")] == [1, 2];
}

test "a shop and a thing are one node, whatever their case and spacing" {
    three_receipts();
    assert len([root --> [?:Shop]]) == 2;
    assert len([root --> [?:Item]]) == 7;
    rows = shop_rows();
    assert [(r.shop, r.receipts, r.spent) for r in rows] == [
        ("Corner Store 24", 1, 9.43),
        ("Greenleaf Market", 2, 20.76),
    ];
}

test "spending adds up in all, by month, by shop and by category" {
    three_receipts();
    assert spending().total == 30.19;
    may = spending("2026-05");
    assert (may.receipts, may.total, may.groups) == (2, 19.95, []);
    by_shop = spending("2026-05", "shop");
    assert [(g.name, g.spent) for g in by_shop.groups] == [
        ("Greenleaf Market", 10.52),
        ("Corner Store 24", 9.43),
    ];
    by_cat = spending("", "category");
    assert [(g.name, g.spent) for g in by_cat.groups] == [
        ("drink", 15.76),
        ("food", 7.48),
        ("household", 6.95),
    ];
    assert spending("2026-07").receipts == 0;
}

test "where a thing was bought, with its lowest and highest price at each shop" {
    three_receipts();
    found = where_bought("MILK 1L");
    assert len(found) == 1;
    assert found[0].thing == "Milk 1L";
    assert [(p.shop, p.lowest, p.highest, p.times) for p in found[0].shops] == [
        ("Greenleaf Market", 1.19, 1.25, 2),
        ("Corner Store 24", 1.45, 1.45, 1),
    ];
    assert [t.thing for t in where_bought("o")] == [
        "Coffee beans",
        "Cola 2L",
        "Dish soap",
        "Orange juice",
        "Paper towels",
    ];
    assert where_bought("caviar") == [];
}

test "deleting a receipt takes only what no other receipt mentions" {
    three_receipts();
    gone = delete_receipt(2);
    assert gone is not None;
    assert gone.shop == "Corner Store 24" and gone.shop_gone;
    assert sorted(gone.things_gone) == ["Cola 2L", "Paper towels"];
    assert [s.name for s in [root --> [?:Shop]]] == ["Greenleaf Market"];
    assert sorted([i.name for i in [root --> [?:Item]]]) == [
        "Bread",
        "Coffee beans",
        "Dish soap",
        "Milk 1L",
        "Orange juice",
    ];
    assert [(p.shop, p.lowest, p.highest) for p in where_bought("milk 1l")[0].shops] == [
        ("Greenleaf Market", 1.19, 1.25),
    ];
    assert [r.receipt for r in receipt_rows()] == [1, 3];
}

test "deleting a receipt keeps a shop another receipt is from" {
    three_receipts();
    gone = delete_receipt(3);
    assert gone is not None and not gone.shop_gone;
    assert gone.things_gone == ["Coffee beans"];
    assert len([root --> [?:Shop]]) == 2;
    assert delete_receipt(3) is None;
    assert delete_receipt(99) is None;
}

test "a thing bought twice on one receipt goes once" {
    add_receipt(
        "Shop",
        "2026-05-01",
        [line("Tea", Category.DRINK, 1.0, 100), line("Tea", Category.DRINK, 1.0, 100)],
    );
    gone = delete_receipt(1);
    assert gone is not None and gone.things_gone == ["Tea"];
    assert len([root --> [?:Item]]) == 0;
}

test "a new receipt takes the next number after the highest kept" {
    three_receipts();
    delete_receipt(2);
    r = add_receipt("Shop", "2026-07-01", []);
    assert r.num == 4;
}
