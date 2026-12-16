def milk(price: int, qty: float = 1.0) -> Bought {
    return Bought(
        thing="Milk 1L", qty=qty, price=price, amount=int(price * qty), category=Category.FOOD
    );
}

def three_receipts {
    add_receipt(
        "Greenleaf Market",
        "2026-05-03",
        [
            milk(119, 2.0),
            Bought(thing="Dish soap", qty=1.0, price=275, amount=275, category=Category.HOUSEHOLD),
            Bought(thing="Orange juice", qty=1.0, price=299, amount=299, category=Category.DRINK),
        ],
    );
    add_receipt(
        "Corner Store 24",
        "2026-05-11",
        [
            milk(145),
            Bought(thing="Cola 2L", qty=2.0, price=189, amount=378, category=Category.DRINK),
        ],
    );
    add_receipt(
        "greenleaf  market",
        "2026-06-01",
        [milk(129), Bought(thing="Bread", qty=1.0, price=240, amount=240, category=Category.FOOD)],
    );
}

def fresh_file(name: str) -> str {
    path = os.path.join(os.environ["NEOJAC_TEST_DIR"], name);
    if os.path.exists(path) {
        os.remove(path);
    }
    return path;
}

test "receipts added by hand are numbered and listed oldest first" {
    three_receipts();
    rows = receipt_rows();
    assert [r.number for r in rows] == [1, 2, 3];
    assert [r.date for r in rows] == ["2026-05-03", "2026-05-11", "2026-06-01"];
    assert rows[0].total == 238 + 275 + 299;
    assert rows[0].items == 3;
}

test "a shop written two ways is one shop" {
    three_receipts();
    shops = shop_rows();
    assert [s.name for s in shops] == ["Corner Store 24", "Greenleaf Market"];
    assert shops[1].receipts == 2;
    assert shops[1].spent == 812 + 369;
}

test "spent in all, in a month, and by shop or category" {
    three_receipts();
    assert spent_rows()[0].amount == 812 + 523 + 369;
    may = spent_rows(month="2026-05");
    assert may[0].amount == 812 + 523;
    by_category = {r.label: r.amount for r in spent_rows(month="2026-05", group="category")};
    assert by_category == {"food": 238 + 145, "household": 275, "drink": 299 + 378};
    by_shop = {r.label: r.amount for r in spent_rows(group="shop")};
    assert by_shop == {"Greenleaf Market": 1181, "Corner Store 24": 523};
    assert spent_rows(month="2025-01") == [];
}

test "where gives each shop with the lowest and highest price" {
    three_receipts();
    rows = price_rows("milk");
    assert [(r.shop, r.lowest, r.highest, r.times) for r in rows] == [
        ("Greenleaf Market", 119, 129, 2),
        ("Corner Store 24", 145, 145, 1),
    ];
    assert price_rows("Milk 1L")[0].thing == "Milk 1L";
}

test "where of a thing never bought is a wrong name" {
    three_receipts();
    try {
        price_rows("caviar");
        assert False, "no error";
    } except NotFound as e {
        assert "caviar" in str(e);
    }
}

test "delete removes the receipt and what only it mentions" {
    three_receipts();
    gone = delete_receipt(2);
    assert gone == ["shop Corner Store 24", "thing Cola 2L"];
    assert [r.number for r in receipt_rows()] == [1, 3];
    assert [s.name for s in shop_rows()] == ["Greenleaf Market"];
    names = [t.name for t in thing_rows()];
    assert names == ["Bread", "Dish soap", "Milk 1L", "Orange juice"];
    assert [(r.shop, r.lowest, r.highest) for r in price_rows("milk")] == [
        ("Greenleaf Market", 119, 129),
    ];
    assert len([root --> [?:Line]]) == 0;
    assert sum([len([r ->:Holds:->]) for r in all_receipts()]) == 5;
}

test "delete keeps a shop and things another receipt mentions" {
    three_receipts();
    assert delete_receipt(3) == ["thing Bread"];
    assert [s.name for s in shop_rows()] == ["Corner Store 24", "Greenleaf Market"];
}

test "delete of a receipt that is not there is a wrong name" {
    three_receipts();
    try {
        delete_receipt(9);
        assert False, "no error";
    } except NotFound as e {
        assert "9" in str(e);
    }
    assert len(receipt_rows()) == 3;
}

test "numbers are not given again after a delete" {
    three_receipts();
    delete_receipt(3);
    r = add_receipt("Corner Store 24", "2026-06-02", [milk(150)]);
    assert r.number == 4;
}

test "what is saved is loaded again as it was" {
    path = fresh_file("roundtrip.json");
    three_receipts();
    delete_receipt(1);
    save(path);
    before = (receipt_rows(), shop_rows(), thing_rows(), spent_rows(group="category"));
    forget();
    assert receipt_rows() == [];
    load(path);
    after = (receipt_rows(), shop_rows(), thing_rows(), spent_rows(group="category"));
    assert after == before;
    assert add_receipt("Corner Store 24", "2026-06-02", [milk(150)]).number == 4;
}

test "loading again replaces what was there" {
    path = fresh_file("twice.json");
    three_receipts();
    save(path);
    load(path);
    load(path);
    assert len(receipt_rows()) == 3;
    assert len(shop_rows()) == 2;
    assert len([root --> [?:Book]]) == 1;
}

test "loading a file that is not there starts empty" {
    three_receipts();
    load(fresh_file("none.json"));
    assert receipt_rows() == [];
    assert add_receipt("Corner Store 24", "2026-06-02", [milk(150)]).number == 1;
}

test "a file that is not Receiptbox's is refused" {
    path = fresh_file("broken.json");
    with open(path, "w") as f {
        f.write("{not json");
    }
    try {
        load(path);
        assert False, "no error";
    } except BadFile as e {
        assert "broken.json" in str(e);
    }
}

test "money and months" {
    assert money(0) == "0.00";
    assert money(1362) == "13.62";
    assert money(-5) == "-0.05";
    assert cents_of(2.38) == 238;
    assert cents_of(1.005 + 0.0) in [100, 101];
    assert month_ok("2026-05");
    assert not month_ok("2026-13");
    assert not month_ok("May");
}
