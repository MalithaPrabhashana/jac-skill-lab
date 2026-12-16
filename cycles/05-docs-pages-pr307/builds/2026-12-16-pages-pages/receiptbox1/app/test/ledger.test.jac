def greenleaf_may -> ReceiptIn {
    return ReceiptIn(
        shop="Greenleaf Market",
        date="2026-05-03",
        lines=[
            LineIn(
                thing="Milk 1L", quantity=2.0, unit_price=1.19, price=2.38, category=Category.FOOD
            ),
            LineIn(
                thing="Bread", quantity=1.0, unit_price=2.40, price=2.40, category=Category.FOOD
            ),
            LineIn(
                thing="Dish soap",
                quantity=1.0,
                unit_price=2.75,
                price=2.75,
                category=Category.HOUSEHOLD,
            ),
            LineIn(
                thing="Orange juice",
                quantity=1.0,
                unit_price=2.99,
                price=2.99,
                category=Category.DRINK,
            ),
        ],
    );
}

def corner_may -> ReceiptIn {
    return ReceiptIn(
        shop="CORNER  STORE",
        date="2026-05-11",
        lines=[
            LineIn(
                thing="milk 1l", quantity=1.0, unit_price=1.35, price=1.35, category=Category.FOOD
            ),
            LineIn(
                thing="Cola", quantity=2.0, unit_price=1.50, price=3.00, category=Category.DRINK
            ),
        ],
    );
}

def scratch(name: str) -> str {
    path = os.path.join(os.environ["NEOJAC_TEST_DIR"], name);
    if os.path.exists(path) {
        os.remove(path);
    }
    return path;
}

test "a receipt added by hand keeps its shop, date, lines and prices in cents" {
    r = add_receipt(greenleaf_may(), "greenleaf.png");
    assert r.number == 1;
    assert shop_of(r).name == "Greenleaf Market";
    assert r.date == "2026-05-03" and r.photo == "greenleaf.png";
    assert [thing_of(l).name for l in lines_of(r)] == [
        "Milk 1L",
        "Bread",
        "Dish soap",
        "Orange juice",
    ];
    assert [l.price for l in lines_of(r)] == [238, 240, 275, 299];
    assert lines_of(r)[0].unit == 119 and lines_of(r)[0].quantity == 2.0;
    assert total_of(r) == 1052;
    assert thing_named("orange juice") is not None;
    assert thing_named("Orange Juice").category == Category.DRINK;
}

test "shops and things are shared between receipts, whatever their capitals and spaces" {
    add_receipt(greenleaf_may());
    add_receipt(corner_may());
    add_receipt(greenleaf_may());
    assert [s.name for s in all_shops()] == ["CORNER STORE", "Greenleaf Market"];
    assert len(all_things()) == 5;
    milk = thing_named("MILK 1L");
    assert milk is not None and len(lines_of_thing(milk)) == 3;
    assert [r.number for r in all_receipts()] == [1, 3, 2];
}

test "a receipt the same as one kept is found" {
    first = add_receipt(greenleaf_may());
    assert same_receipt(greenleaf_may()) == first;
    assert same_receipt(corner_may()) is None;
    other = greenleaf_may();
    other.date = "2026-05-04";
    assert same_receipt(other) is None;
}

test "deleting a receipt takes its lines and what no other receipt mentions, and nothing else" {
    add_receipt(greenleaf_may());
    corner = add_receipt(corner_may());
    assert corner.number == 2;
    gone = delete_receipt(2);
    assert gone.shops == ["CORNER STORE"];
    assert gone.things == ["Cola"];
    assert [s.name for s in all_shops()] == ["Greenleaf Market"];
    assert sorted([t.name for t in all_things()]) == [
        "Bread",
        "Dish soap",
        "Milk 1L",
        "Orange juice",
    ];
    milk = thing_named("Milk 1L");
    assert milk is not None and len(lines_of_thing(milk)) == 1;
    assert len([root --> [?:Receipt]]) == 1;
    assert len([root --> [?:Thing]]) == 4;
    assert len([root --> [?:Shop]]) == 1;
}

test "deleting one of two receipts from a shop keeps the shop" {
    add_receipt(greenleaf_may());
    add_receipt(greenleaf_may());
    gone = delete_receipt(1);
    assert gone.shops == [] and gone.things == [];
    assert len(all_shops()) == 1 and len(all_things()) == 4;
    assert [r.number for r in all_receipts()] == [2];
}

test "deleting a receipt that is not kept is NotFound" {
    add_receipt(greenleaf_may());
    try {
        delete_receipt(7);
        assert False, "no error";
    } except NotFound as e {
        assert "no receipt 7" in str(e);
    }
    assert len(all_receipts()) == 1;
}

test "numbers are never given twice, even after a delete" {
    add_receipt(greenleaf_may());
    add_receipt(corner_may());
    delete_receipt(2);
    assert add_receipt(corner_may()).number == 3;
}

test "a receipt with no shop, a wrong date or no lines is refused" {
    bad = greenleaf_may();
    bad.shop = "  ";
    for (r, why) in [(bad, "no shop")] {
        try {
            add_receipt(r);
            assert False, "kept";
        } except BadData as e {
            assert why in str(e);
        }
    }
    for day in ["03/05/2026", "2026-02-30", ""] {
        dated = greenleaf_may();
        dated.date = day;
        try {
            add_receipt(dated);
            assert False, f"kept {day}";
        } except BadData {}
    }
    empty = greenleaf_may();
    empty.lines = [];
    try {
        add_receipt(empty);
        assert False, "kept with no lines";
    } except BadData as e {
        assert "no lines" in str(e);
    }
    assert all_receipts() == [] and all_shops() == [] and all_things() == [];
}

test "saved receipts load again as they were" {
    path = scratch("saved.json");
    add_receipt(greenleaf_may(), "a.png");
    add_receipt(corner_may());
    delete_receipt(1);
    add_receipt(greenleaf_may(), "b.png");
    save(path);
    for r in all_receipts() {
        delete_receipt(r.number);
    }
    assert all_receipts() == [] and all_shops() == [] and all_things() == [];
    load(path);
    assert [(r.number, shop_of(r).name, r.date, r.photo, total_of(r)) for r in all_receipts()] == [
        (3, "Greenleaf Market", "2026-05-03", "b.png", 1052),
        (2, "CORNER STORE", "2026-05-11", "", 435),
    ];
    assert thing_named("cola").category == Category.DRINK;
    assert add_receipt(corner_may()).number == 4;
}

test "no data file is no receipts" {
    load(scratch("missing.json"));
    assert all_receipts() == [];
}

test "a data file that is not Receiptbox's is BadData" {
    path = scratch("broken.json");
    with open(path, "w") as f {
        f.write("{not json");
    }
    try {
        load(path);
        assert False, "loaded";
    } except BadData as e {
        assert "is not a Receiptbox file" in str(e);
    }
}

test "loading starts from what the file holds, whatever was there before" {
    path = scratch("again.json");
    add_receipt(greenleaf_may());
    add_receipt(corner_may());
    save(path);
    load(path);
    load(path);
    assert [r.number for r in all_receipts()] == [1, 2];
    assert len([root --> [?:Shop]]) == 2 and len([root --> [?:Thing]]) == 5;
    assert len([root --> [?:Line]]) == 0;
    forget();
    assert [root -->] == [];
    assert add_receipt(corner_may()).number == 1;
}
