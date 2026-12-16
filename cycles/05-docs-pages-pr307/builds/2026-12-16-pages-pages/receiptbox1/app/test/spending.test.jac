def line(thing: str, quantity: float, each: float, kind: Category) -> LineIn {
    return LineIn(
        thing=thing,
        quantity=quantity,
        unit_price=each,
        price=round(quantity * each, 2),
        category=kind,
    );
}

def three_receipts {
    add_receipt(
        ReceiptIn(
            shop="Greenleaf Market",
            date="2026-05-03",
            lines=[
                line("Milk 1L", 2.0, 1.19, Category.FOOD),
                line("Dish soap", 1.0, 2.75, Category.HOUSEHOLD),
                line("Orange juice", 1.0, 2.99, Category.DRINK),
            ],
        ),
    );
    add_receipt(
        ReceiptIn(
            shop="Corner Store",
            date="2026-05-11",
            lines=[
                line("Milk 1L", 1.0, 1.35, Category.FOOD),
                line("Cola", 2.0, 1.50, Category.DRINK),
            ],
        ),
    );
    add_receipt(
        ReceiptIn(
            shop="Greenleaf Market",
            date="2026-06-01",
            lines=[
                line("Milk 1L", 1.0, 1.25, Category.FOOD),
                line("Oat milk", 1.0, 2.10, Category.FOOD),
            ],
        ),
    );
}

test "money is shown with two places" {
    assert money(0) == "0.00";
    assert money(5) == "0.05";
    assert money(1052) == "10.52";
    assert money(-150) == "-1.50";
}

test "a month is YYYY-MM" {
    assert check_month(" 2026-05 ") == "2026-05";
    for wrong in ["2026-5", "2026-13", "May", "2026-05-01"] {
        try {
            check_month(wrong);
            assert False, wrong;
        } except ValueError {}
    }
}

test "shops are totalled, most spent first" {
    three_receipts();
    totals = shop_totals();
    assert [(t.name, t.receipts, t.spent) for t in totals] == [
        ("Greenleaf Market", 2, 1147),
        ("Corner Store", 1, 435),
    ];
}

test "spent in all, in a month, by shop and by category" {
    three_receipts();
    everything = spent();
    assert everything.total == 1582 and everything.receipts == 3 and everything.parts == [];
    may = spent("2026-05");
    assert may.total == 1247 and may.receipts == 2;
    by_shop = spent("2026-05", "shop");
    assert [(p.label, p.spent) for p in by_shop.parts] == [
        ("Greenleaf Market", 812),
        ("Corner Store", 435),
    ];
    by_kind = spent("", "category");
    assert [(p.label, p.spent) for p in by_kind.parts] == [
        ("food", 708),
        ("drink", 599),
        ("household", 275),
    ];
    assert spent("2026-07").total == 0;
}

test "spent refuses a split it does not know" {
    try {
        spent("", "colour");
        assert False, "no error";
    } except ValueError {}
}

test "where gives every shop with the lowest and highest price of one" {
    three_receipts();
    found = where("milk 1l");
    assert len(found) == 1;
    milk = found[0];
    assert milk.thing == "Milk 1L" and milk.category == "food";
    assert [(p.shop, p.lowest, p.highest, p.times) for p in milk.shops] == [
        ("Greenleaf Market", 119, 125, 2),
        ("Corner Store", 135, 135, 1),
    ];
}

test "where finds things by a word of their name when none has the name" {
    three_receipts();
    assert sorted([t.thing for t in where("MILK")]) == ["Milk 1L", "Oat milk"];
    assert [t.thing for t in where("oat")] == ["Oat milk"];
}

test "where a thing never bought is NotFound" {
    three_receipts();
    try {
        where("caviar");
        assert False, "found";
    } except NotFound as e {
        assert "caviar" in str(e);
    }
}

test "the texts the commands print" {
    three_receipts();
    shops = shops_text();
    assert shops.split("\n")[0].split() == ["Shop", "Receipts", "Spent"];
    assert "Greenleaf Market" in shops and "11.47" in shops;
    listed = receipts_text();
    assert len(listed.split("\n")) == 4;
    assert "2026-05-11" in listed and "4.35" in listed;
    assert len(receipts_text("2026-06").split("\n")) == 2;
    with_lines = receipts_text("2026-05", True);
    assert "Receipt 1: Greenleaf Market, 2026-05-03" in with_lines and "Orange juice" in with_lines;
    assert spent_text("2026-05") == "Spent in 2026-05: 12.47 on 2 receipts";
    assert "household" in spent_text("", "category");
    assert spent_text("2027-01").startswith("Nothing was spent in 2027-01");
    where = where_text("milk 1l");
    assert "Milk 1L (food)" in where and "1.19" in where and "1.25" in where and "1.35" in where;
    assert "Cola" in things_text("drink") and "Milk" not in things_text("drink");
}

test "texts with nothing kept say so" {
    assert "No receipts are kept yet" in shops_text();
    assert "No receipts are kept yet" in receipts_text();
    assert spent_text().startswith("Nothing was spent in all");
}
