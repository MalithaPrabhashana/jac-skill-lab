import os;

def fresh(name: str) -> Store {
    path = os.path.join(os.environ.get("NEOJAC_TEST_DIR", "."), name + ".db");
    if os.path.exists(path) {
        os.remove(path);
    }
    return open_store(path);
}

def line(thing: str, qty: float, unit: float, category: Category) -> ReadLine {
    return ReadLine(
        thing=thing, qty=qty, unit_price=unit, total=round(qty * unit, 2), category=category
    );
}

def greenleaf_may -> ReadReceipt {
    return ReadReceipt(
        shop="Greenleaf Market",
        date="2026-05-03",
        lines=[
            line("Milk 1L", 2, 1.19, Category.FOOD),
            line("Bread", 1, 2.40, Category.FOOD),
            line("Apples 1kg", 1, 3.10, Category.FOOD),
            line("Dish soap", 1, 2.75, Category.HOUSEHOLD),
            line("Orange juice", 1, 2.99, Category.DRINK),
        ],
    );
}

def corner_may -> ReadReceipt {
    return ReadReceipt(
        shop="Corner Store 24",
        date="2026-05-11",
        lines=[
            line("Milk 1L", 1, 1.45, Category.FOOD),
            line("Cola 2L", 2, 1.89, Category.DRINK),
            line("Paper towels", 1, 4.20, Category.HOUSEHOLD),
        ],
    );
}

def greenleaf_june -> ReadReceipt {
    return ReadReceipt(
        shop="Greenleaf Market",
        date="2026-06-01",
        lines=[
            line("Milk 1L", 3, 1.09, Category.FOOD),
            line("Coffee beans", 1, 8.50, Category.FOOD),
            line("Bananas", 6, 0.25, Category.FOOD),
            line("Laundry liquid", 1, 6.99, Category.HOUSEHOLD),
        ],
    );
}

def three(name: str) -> Store {
    s = fresh(name);
    s.add(greenleaf_may());
    s.add(corner_may());
    s.add(greenleaf_june());
    return s;
}

def count(s: Store, table: str) -> int {
    return int(s.db.execute(f"SELECT COUNT(*) FROM {table}").fetchone()[0]);
}

test "money is written with two decimals" {
    assert money(0) == "0.00";
    assert money(5) == "0.05";
    assert money(1362) == "13.62";
    assert money(-250) == "-2.50";
    assert cents(1.19 * 2) == 238;
}

test "an empty store has nothing" {
    s = fresh("empty");
    assert s.shops() == [];
    assert s.receipts() == [];
    assert s.spent()[0].spent == 0;
}

test "receipts added by hand are kept with their shops and lines" {
    s = three("kept");
    rs = s.receipts();
    assert [r.id for r in rs] == [1, 2, 3];
    assert [r.shop for r in rs] == ["Greenleaf Market", "Corner Store 24", "Greenleaf Market"];
    assert [r.total for r in rs] == [1362, 943, 2026];
    assert [r.lines for r in rs] == [5, 3, 4];
    shops = s.shops();
    assert [(p.name, p.receipts, p.spent) for p in shops] == [
        ("Corner Store 24", 1, 943),
        ("Greenleaf Market", 2, 3388),
    ];
    assert count(s, "things") == 10;
}

test "what is kept is there after the store is opened again" {
    s = three("reopen");
    s.close();
    path = os.path.join(os.environ.get("NEOJAC_TEST_DIR", "."), "reopen.db");
    again = open_store(path);
    assert len(again.receipts()) == 3;
    assert again.spent()[0].spent == 943 + 1362 + 2026;
}

test "a shop's name is one shop whatever its case" {
    s = fresh("case");
    s.add(greenleaf_may());
    r = greenleaf_june();
    r.shop = "GREENLEAF MARKET";
    s.add(r);
    assert len(s.shops()) == 1;
}

test "spent in all, by month, by shop and by category" {
    s = three("spent");
    assert s.spent()[0].spent == 4331;
    assert s.spent("2026-05")[0].spent == 2305;
    assert s.spent("2026-07")[0].spent == 0;
    by_shop = s.spent("2026-05", "shop");
    assert [(t.key, t.spent) for t in by_shop] == [
        ("Greenleaf Market", 1362),
        ("Corner Store 24", 943),
    ];
    by_cat = s.spent("", "category");
    assert [(t.key, t.spent) for t in by_cat] == [
        ("food", 2260),
        ("household", 1394),
        ("drink", 677),
    ];
    assert s.spent("2026-05", "category")[2].key == "drink";
    assert s.spent("2026-07", "shop") == [];
}

test "where gives each shop with its lowest and highest price" {
    s = three("where");
    found = s.where("milk 1l");
    assert len(found) == 1 and found[0].thing == "Milk 1L";
    assert [(p.shop, p.lowest, p.highest, p.bought) for p in found[0].shops] == [
        ("Greenleaf Market", 109, 119, 2),
        ("Corner Store 24", 145, 145, 1),
    ];
    part = s.where("milk");
    assert [t.thing for t in part] == ["Milk 1L"];
    try {
        s.where("caviar");
        assert False, "caviar was found";
    } except NotFound {}
}

test "lines can be picked by month, shop, category and thing" {
    s = three("lines");
    assert len(s.lines()) == 12;
    assert len(s.lines(receipt_id=2)) == 3;
    drinks = s.lines(month="2026-05", category="drink");
    assert [l.thing for l in drinks] == ["Orange juice", "Cola 2L"];
    assert [l.total for l in s.lines(shop="corner", thing="cola")] == [378];
}

test "delete removes the receipt, its lines, and only what no other receipt mentions" {
    s = three("delete");
    gone = s.delete(2);
    assert gone.shop == "Corner Store 24" and gone.total == 943;
    assert [r.id for r in s.receipts()] == [1, 3];
    assert [p.name for p in s.shops()] == ["Greenleaf Market"];
    assert count(s, "lines") == 9;
    names = [str(r[0]) for r in s.db.execute("SELECT name FROM things ORDER BY name").fetchall()];
    assert "Cola 2L" not in names and "Paper towels" not in names;
    assert "Milk 1L" in names;
    assert count(s, "things") == 8;
    assert [(p.shop, p.lowest) for p in s.where("Milk 1L")[0].shops] == [("Greenleaf Market", 109)];
    s.delete(1);
    assert [p.name for p in s.shops()] == ["Greenleaf Market"];
    assert count(s, "things") == 4;
    try {
        s.delete(2);
        assert False, "receipt 2 was deleted twice";
    } except NotFound {}
}
