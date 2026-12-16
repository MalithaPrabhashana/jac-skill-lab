import os;

def line(thing: str, category: str, quantity: float, unit_price: float) -> LineRow {
    return LineRow(
        thing=thing,
        category=category,
        quantity=quantity,
        unit_price=unit_price,
        amount=round(quantity * unit_price, 2),
    );
}

def stock {
    add_receipt(
        "GREENLEAF MARKET",
        "2026-05-03",
        [
            line("Milk 1L", "food", 2.0, 1.19),
            line("Bread", "food", 1.0, 2.40),
            line("Apples 1kg", "food", 1.0, 3.10),
            line("Dish soap", "household", 1.0, 2.75),
            line("Orange juice", "drink", 1.0, 2.99),
        ],
    );
    add_receipt(
        "CORNER STORE 24",
        "2026-05-11",
        [
            line("Milk 1L", "food", 1.0, 1.45),
            line("Cola 2L", "drink", 2.0, 1.89),
            line("Paper towels", "household", 1.0, 4.20),
        ],
    );
    add_receipt(
        "Greenleaf  Market",
        "2026-06-01",
        [line("milk 1l", "food", 1.0, 1.25), line("Coffee beans", "drink", 1.0, 7.50)],
    );
}

def test_file(name: str) -> str {
    path = os.path.join(os.environ["NEOJAC_TEST_DIR"], name);
    if os.path.exists(path) {
        os.remove(path);
    }
    return path;
}

test "receipts added by hand are kept with their shops and lines" {
    stock();
    rows = receipt_rows();
    assert [r.number for r in rows] == [1, 2, 3];
    assert [r.shop for r in rows] == ["GREENLEAF MARKET", "CORNER STORE 24", "GREENLEAF MARKET"];
    assert [r.lines for r in rows] == [5, 3, 2];
    assert [round(r.total, 2) for r in rows] == [13.62, 9.43, 8.75];
    assert len([root --> [?:Shop]]) == 2;
    assert len([root --> [?:Thing]]) == 8;
    lines = receipt_lines(2);
    assert [ln.thing for ln in lines] == ["Milk 1L", "Cola 2L", "Paper towels"];
    assert lines[1].quantity == 2.0 and lines[1].unit_price == 1.89 and lines[1].amount == 3.78;
}

test "shops list what was spent at each" {
    stock();
    shops = shop_rows();
    assert [(s.name, s.receipts, round(s.spent, 2)) for s in shops] == [
        ("CORNER STORE 24", 1, 9.43),
        ("GREENLEAF MARKET", 2, 22.37),
    ];
}

test "spent in all, by month, by shop and by category" {
    stock();
    assert round(spending().total, 2) == 31.80;
    may = spending("2026-05");
    assert round(may.total, 2) == 23.05 and may.receipts == 2;
    assert spending("2026-07").total == 0.0;
    by_shop = spending("", "shop");
    assert [(g.label, round(g.spent, 2)) for g in by_shop.groups] == [
        ("GREENLEAF MARKET", 22.37),
        ("CORNER STORE 24", 9.43),
    ];
    by_kind = spending("2026-05", "category");
    assert [(g.label, round(g.spent, 2)) for g in by_kind.groups] == [
        ("food", 9.33),
        ("household", 6.95),
        ("drink", 6.77),
    ];
    assert receipt_rows("2026-06")[0].number == 3;
}

test "where a thing was bought, with the lowest and highest price" {
    stock();
    found = prices_of("milk 1l");
    assert len(found) == 1 and found[0].thing == "Milk 1L" and found[0].category == "food";
    assert [(p.shop, p.lowest, p.highest, p.times) for p in found[0].shops] == [
        ("GREENLEAF MARKET", 1.19, 1.25, 2),
        ("CORNER STORE 24", 1.45, 1.45, 1),
    ];
    assert [tp.thing for tp in prices_of("milk")] == ["Milk 1L"];
    assert [tp.thing for tp in prices_of("l")] == [
        "Apples 1kg",
        "Cola 2L",
        "Milk 1L",
        "Paper towels",
    ];
    assert prices_of("bananas") == [];
}

test "deleting a receipt takes only what no other receipt mentions" {
    stock();
    assert drop_receipt(3);
    assert [r.number for r in receipt_rows()] == [1, 2];
    assert [s.name for s in shop_rows()] == ["CORNER STORE 24", "GREENLEAF MARKET"];
    assert find_thing("Coffee beans") is None;
    assert find_thing("Milk 1L") is not None;
    assert [(p.shop, p.lowest, p.highest) for p in prices_of("milk")[0].shops] == [
        ("GREENLEAF MARKET", 1.19, 1.19),
        ("CORNER STORE 24", 1.45, 1.45),
    ];
    assert drop_receipt(2);
    assert [s.name for s in shop_rows()] == ["GREENLEAF MARKET"];
    assert find_thing("Cola 2L") is None and find_thing("Paper towels") is None;
    assert find_thing("Milk 1L") is not None;
    assert len([root --> [?:Line]]) == 0;
    assert not drop_receipt(2);
    assert not drop_receipt(99);
    assert drop_receipt(1);
    assert [root -->] == [];
}

test "numbers are not given again after a delete" {
    stock();
    drop_receipt(3);
    r = add_receipt("Kiosk", "2026-06-02", [line("Water", "drink", 1.0, 0.80)]);
    assert r.number == 4;
}

test "the book is the same after it is saved and opened" {
    stock();
    drop_receipt(2);
    path = test_file("saved.json");
    save_book(path);
    before = book_data();
    for n in [root -->] {
        del n;
    }
    next_number = 1;
    assert receipt_rows() == [];
    open_book(path);
    assert book_data() == before;
    assert [r.number for r in receipt_rows()] == [1, 3];
    assert add_receipt("Kiosk", "", []).number == 4;
}

test "a book file that is not one is refused" {
    path = test_file("broken.json");
    with open(path, "w") as f {
        f.write("not json");
    }
    try {
        open_book(path);
        assert False, "no error";
    } except BookError as e {
        assert "can't be read" in str(e);
    }
}

test "a missing book file is an empty book" {
    open_book(test_file("none.json"));
    assert receipt_rows() == [];
}

test "dates the receipt does not give in full are kept as none" {
    assert checked_date("2026-05-03") == "2026-05-03";
    assert checked_date(" 2026-05-03 ") == "2026-05-03";
    assert checked_date("03/05/2026") == "";
    assert checked_date("2026-13-01") == "";
    assert checked_date("") == "";
}

test "a draft from the model keeps its lines and their categories" {
    d = Draft(
        is_receipt=True,
        shop="Kiosk",
        date="2026-06-02",
        lines=[
            DraftLine(
                thing="Water", quantity=2.0, unit_price=0.8, amount=1.6, category=Category.DRINK
            ),
            DraftLine(thing=" ", quantity=1.0, unit_price=0.0, amount=0.0, category=Category.OTHER),
        ],
    );
    r = keep_draft(d, "kiosk.png", "abc");
    assert receipt_lines(r.number)[0].category == "drink";
    assert len(receipt_lines(r.number)) == 1;
    assert receipt_with_digest("abc") == r.number;
    assert receipt_with_digest("other") == 0;
}
