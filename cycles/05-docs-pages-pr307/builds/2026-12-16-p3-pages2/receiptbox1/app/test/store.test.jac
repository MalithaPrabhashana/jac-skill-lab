def stock;
def data_path(name: str) -> str;

impl stock {
    add_receipt(
        "GREENLEAF MARKET",
        "2026-05-03",
        [
            NewLine(thing="Milk 1L", quantity=2.0, unit_price=1.19, total=2.38, category="drink"),
            NewLine(thing="Bread", quantity=1.0, unit_price=2.40, total=2.40, category="food"),
            NewLine(thing="Apples 1kg", quantity=1.0, unit_price=3.10, total=3.10, category="food"),
            NewLine(
                thing="Dish soap", quantity=1.0, unit_price=2.75, total=2.75, category="household"
            ),
            NewLine(
                thing="Orange juice", quantity=1.0, unit_price=2.99, total=2.99, category="drink"
            ),
        ],
    );
    add_receipt(
        "CORNER STORE 24",
        "2026-05-11",
        [
            NewLine(thing="Milk 1L", quantity=1.0, unit_price=1.45, total=1.45, category="drink"),
            NewLine(thing="Cola 2L", quantity=2.0, unit_price=1.89, total=3.78, category="drink"),
            NewLine(
                thing="Paper towels",
                quantity=1.0,
                unit_price=4.20,
                total=4.20,
                category="household",
            ),
        ],
    );
    add_receipt(
        "Greenleaf Market",
        "2026-06-01",
        [NewLine(thing="milk 1l", quantity=1.0, unit_price=1.25, total=1.25, category="drink")],
    );
}

impl data_path(name: str) -> str {
    path = os.path.join(os.environ["NEOJAC_TEST_DIR"], name);
    if os.path.exists(path) {
        os.remove(path);
    }
    return path;
}

test "receipts added by hand are numbered and listed oldest first" {
    stock();
    rows = all_receipts();
    assert [r.number for r in rows] == [1, 2, 3];
    assert [r.date for r in rows] == ["2026-05-03", "2026-05-11", "2026-06-01"];
    assert rows[0].shop == "GREENLEAF MARKET" and rows[0].lines == 5;
    assert rows[0].total == 13.62;
    assert rows[1].total == 9.43;
    assert [r.number for r in all_receipts("2026-06")] == [3];
}

test "a shop and a thing are the same whatever their case" {
    stock();
    shops = all_shops();
    assert [s.name for s in shops] == ["CORNER STORE 24", "GREENLEAF MARKET"];
    assert shops[1].receipts == 2;
    assert shops[1].spent == 14.87;
    assert len([root --> [?:Item]]) == 7;
}

test "spent in all, in a month, by shop and by category" {
    stock();
    assert [(r.label, r.total) for r in spent()] == [("total", 24.30)];
    assert [(r.label, r.total) for r in spent("2026-05")] == [("total", 23.05)];
    assert [(r.label, r.total) for r in spent("2026-07")] == [];
    by_shop = spent("2026-05", "shop");
    assert [(r.label, r.total) for r in by_shop] == [
        ("GREENLEAF MARKET", 13.62),
        ("CORNER STORE 24", 9.43),
    ];
    by_category = {r.label: r.total for r in spent("", "category")};
    assert by_category == {"drink": 11.85, "household": 6.95, "food": 5.50, "other": 0.0};
}

test "where lists each shop with the lowest and highest price" {
    stock();
    found = where("milk");
    assert len(found) == 1 and found[0].thing == "Milk 1L";
    places = {p.shop: (p.lowest, p.highest, p.times) for p in found[0].places};
    assert places == {"GREENLEAF MARKET": (1.19, 1.25, 2), "CORNER STORE 24": (1.45, 1.45, 1)};
    assert [p.shop for p in found[0].places] == ["GREENLEAF MARKET", "CORNER STORE 24"];
    assert where("caviar") == [];
    assert [t.thing for t in where("l")] == ["Apples 1kg", "Cola 2L", "Milk 1L", "Paper towels"];
}

test "deleting a receipt takes its lines, and only the shop and things no other receipt mentions" {
    stock();
    row = delete_receipt(2);
    assert row is not None and row.shop == "CORNER STORE 24" and row.lines == 3;
    assert [s.name for s in all_shops()] == ["GREENLEAF MARKET"];
    assert sorted([i.name for i in [root --> [?:Item]]]) == [
        "Apples 1kg",
        "Bread",
        "Dish soap",
        "Milk 1L",
        "Orange juice",
    ];
    assert len(lines_bought()) == 6;
    assert delete_receipt(2) is None;
    assert delete_receipt(3) is not None;
    assert [s.name for s in all_shops()] == ["GREENLEAF MARKET"];
    assert len([root --> [?:Item]]) == 5;
    assert delete_receipt(1) is not None;
    assert all_shops() == [] and [root --> [?:Item]] == [];
}

test "numbers are not given again after a delete" {
    stock();
    delete_receipt(3);
    r = add_receipt(
        "Kiosk", "2026-06-02", [NewLine(thing="Gum", quantity=1.0, unit_price=0.5, total=0.5)]
    );
    assert r.number == 4;
}

test "lines can be picked by month, shop, category, thing and receipt" {
    stock();
    assert len(lines_bought(month="2026-05")) == 8;
    assert [l.thing for l in lines_bought(shop="corner store 24", category="drink")] == [
        "Milk 1L",
        "Cola 2L",
    ];
    assert [l.total for l in lines_bought(thing="milk")] == [2.38, 1.45, 1.25];
    assert [l.thing for l in lines_bought(receipt=3)] == ["Milk 1L"];
}

test "what is saved is loaded back the same" {
    path = data_path("roundtrip.json");
    stock();
    delete_receipt(1);
    save(path);
    before = [(r.number, r.date, r.shop, r.lines, r.total) for r in all_receipts()];
    things = sorted([(i.name, i.category) for i in [root --> [?:Item]]]);
    load(path);
    assert [(r.number, r.date, r.shop, r.lines, r.total) for r in all_receipts()] == before;
    assert sorted([(i.name, i.category) for i in [root --> [?:Item]]]) == things;
    r = add_receipt("Kiosk", "2026-06-02", []);
    assert r.number == 4;
}

test "a missing file is an empty store, and a broken one is refused" {
    path = data_path("broken.json");
    load(path);
    assert all_receipts() == [];
    with open(path, "w") as f {
        f.write("{not json");
    }
    try {
        load(path);
        assert False, "no StoreError";
    } except StoreError as e {
        assert "not a Receiptbox file" in str(e);
    }
}
