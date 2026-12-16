def line(thing: str, qty: float, unit: float, category: Category) -> Bought {
    return Bought(thing=thing, qty=qty, unit_price=unit, amount=qty * unit, category=category);
}

def stock {
    add_receipt(
        ReadReceipt(
            shop="Greenleaf Market",
            date="2026-05-03",
            lines=[
                line("Milk 1L", 2.0, 1.19, Category.FOOD),
                line("Bread", 1.0, 2.40, Category.FOOD),
                line("Dish soap", 1.0, 2.75, Category.HOUSEHOLD),
                line("Orange juice", 1.0, 2.99, Category.DRINK),
            ],
        ),
        "greenleaf-2026-05-03.png",
    );
    add_receipt(
        ReadReceipt(
            shop="Corner Store 24",
            date="2026-05-11",
            lines=[
                line("Milk 1L", 1.0, 1.45, Category.FOOD),
                line("Cola 2L", 2.0, 1.89, Category.DRINK),
                line("Paper towels", 1.0, 4.20, Category.HOUSEHOLD),
            ],
        ),
        "cornerstore-2026-05-11.png",
    );
    add_receipt(
        ReadReceipt(
            shop="GREENLEAF  market",
            date="2026-06-01",
            lines=[
                line("milk 1l", 3.0, 1.09, Category.FOOD),
                line("Coffee beans", 1.0, 8.50, Category.DRINK),
            ],
        ),
        "greenleaf-2026-06-01.png",
    );
}

def fresh_file(name: str) -> str {
    path = os.path.join(os.environ["NEOJAC_TEST_DIR"], name);
    if os.path.exists(path) {
        os.remove(path);
    }
    return path;
}

test "a receipt keeps its shop, date and lines" {
    stock();
    rows = receipts();
    assert [r.number for r in rows] == [1, 2, 3];
    first = rows[0];
    assert first.shop == "Greenleaf Market" and first.date == "2026-05-03";
    assert [l.thing for l in first.lines] == ["Milk 1L", "Bread", "Dish soap", "Orange juice"];
    assert first.lines[0].qty == 2.0
        and first.lines[0].unit == 119
        and first.lines[0].amount == 238;
    assert first.cents == 238 + 240 + 275 + 299;
}

test "the same shop and thing are found again whatever their case" {
    stock();
    assert sorted([s.name for s in shops()]) == ["Corner Store 24", "Greenleaf Market"];
    assert len([root --> [?:Thing]]) == 7;
    greenleaf = [s for s in shops() if s.name == "Greenleaf Market"][0];
    assert greenleaf.receipts == 2 and greenleaf.cents == 1052 + 327 + 850;
}

test "spent adds up by month, shop and category" {
    stock();
    assert spent()[0].cents == 1052 + 943 + 1177;
    assert spent("2026-05")[0].cents == 1052 + 943;
    assert spent("2026-07")[0].cents == 0;
    by_shop = {t.key: t.cents for t in spent("2026-05", "shop")};
    assert by_shop == {"Greenleaf Market": 1052, "Corner Store 24": 943};
    by_kind = {t.key: t.cents for t in spent("2026-05", "category")};
    assert by_kind == {"food": 238 + 240 + 145, "household": 275 + 420, "drink": 299 + 378};
}

test "where gives each shop with the lowest and highest price" {
    stock();
    rows = where("MILK");
    assert [(p.shop, p.lowest, p.highest, p.times) for p in rows] == [
        ("Greenleaf Market", 109, 119, 2),
        ("Corner Store 24", 145, 145, 1),
    ];
    assert where("milk 1l")[0].thing == "Milk 1L";
    try {
        where("caviar");
        assert False, "caviar was found";
    } except NotFound {}
}

test "delete takes a receipt's lines and what no other receipt mentions" {
    stock();
    gone = delete_receipt(2);
    assert gone.shop == "Corner Store 24";
    assert [s.name for s in shops()] == ["Greenleaf Market"];
    names = sorted([t.name for t in [root --> [?:Thing]]]);
    assert names == ["Bread", "Coffee beans", "Dish soap", "Milk 1L", "Orange juice"];
    assert [(p.shop, p.times) for p in where("milk")] == [("Greenleaf Market", 2)];
    delete_receipt(1);
    assert [s.name for s in shops()] == ["Greenleaf Market"];
    assert sorted([t.name for t in [root --> [?:Thing]]]) == ["Coffee beans", "Milk 1L"];
    try {
        delete_receipt(1);
        assert False, "deleted twice";
    } except NotFound {}
}

test "what is saved is loaded again, numbers and all" {
    path = fresh_file("saved.json");
    stock();
    delete_receipt(3);
    save(path);
    for n in [root -->] {
        root del --> n;
    }
    next_number = 1;
    assert receipts() == [];
    load(path);
    rows = receipts();
    assert [(r.number, r.shop, r.cents) for r in rows] == [
        (1, "Greenleaf Market", 1052),
        (2, "Corner Store 24", 943),
    ];
    assert next_number == 4;
    assert {t.name: t.category for t in [root --> [?:Thing]]}["Paper towels"] == "household";
}

test "a file that is no receiptbox file is refused" {
    path = fresh_file("broken.json");
    with open(path, "w") as f {
        f.write("{\"receipts\": 3}");
    }
    try {
        load(path);
        assert False, "loaded";
    } except BadData {}
}

test "money is written with two decimals" {
    assert money(943) == "9.43" and money(5) == "0.05" and money(-120) == "-1.20";
    assert cents(1.45) == 145 and cents(2.0 * 1.19) == 238;
}
