import os;
import tempfile;

def stock {
    clear_box();
    keep_receipt(
        "Greenleaf Market",
        "2026-05-03",
        [
            ("Milk 1L", 2.0, 119, "food"),
            ("Bread", 1.0, 240, "food"),
            ("Dish soap", 1.0, 275, "household"),
            ("Orange juice", 1.0, 299, "drink"),
        ],
    );
    keep_receipt(
        "Corner Store 24",
        "2026-05-11",
        [
            ("Milk 1L", 1.0, 145, "food"),
            ("Cola 2L", 2.0, 189, "drink"),
            ("Paper towels", 1.0, 420, "household"),
        ],
    );
    keep_receipt(
        "GREENLEAF  market",
        "2026-06-01",
        [("milk 1l", 3.0, 109, "food"), ("Coffee beans", 1.0, 850, "food")],
    );
}

test "receipts are numbered and listed oldest first" {
    stock();
    rows = receipt_rows();
    assert [r.number for r in rows] == [1, 2, 3];
    assert [r.total for r in rows] == [10.52, 9.43, 11.77];
    assert rows[0].lines == 4;
    assert [r.number for r in receipt_rows("2026-05")] == [1, 2];
}

test "a shop and a thing are kept once, whatever their case" {
    stock();
    rows = shop_rows();
    assert [s.name for s in rows] == ["Corner Store 24", "Greenleaf Market"];
    assert rows[1].receipts == 2;
    assert rows[1].spent == 22.29;
    assert len([t for t in thing_rows() if t.name == "Milk 1L"]) == 1;
    assert [t.times for t in thing_rows() if t.name == "Milk 1L"] == [3];
}

test "spending in all, by month, by shop and by category" {
    stock();
    assert spending().total == 31.72;
    assert spending("2026-05").total == 19.95;
    assert spending("2026-07").total == 0.0;
    by_shop = spending("", "shop");
    assert [(r.name, r.spent) for r in by_shop.rows] == [
        ("Greenleaf Market", 22.29),
        ("Corner Store 24", 9.43),
    ];
    by_kind = spending("2026-05", "category");
    assert [(r.name, r.spent) for r in by_kind.rows] == [
        ("household", 6.95),
        ("drink", 6.77),
        ("food", 6.23),
    ];
}

test "a wrong month or split is refused" {
    stock();
    try {
        spending("May");
        assert False;
    } except ValueError {}
    try {
        spending("", "colour");
        assert False;
    } except ValueError {}
}

test "where gives each shop with its lowest and highest price" {
    stock();
    p = prices_of("milk 1L");
    assert p.thing == "Milk 1L";
    assert p.category == "food";
    assert [(r.shop, r.lowest, r.highest, r.times) for r in p.shops] == [
        ("Greenleaf Market", 1.09, 1.19, 2),
        ("Corner Store 24", 1.45, 1.45, 1),
    ];
    try {
        prices_of("Butter");
        assert False;
    } except NotFound {}
    assert things_like("milk") == ["Milk 1L"];
}

test "deleting a receipt takes what only it mentions, and nothing else" {
    stock();
    gone = delete_receipt(2);
    assert gone.shop == "Corner Store 24";
    assert [s.name for s in shop_rows()] == ["Greenleaf Market"];
    names = [t.name for t in thing_rows()];
    assert "Cola 2L" not in names and "Paper towels" not in names;
    assert "Milk 1L" in names;
    assert [r.shop for r in prices_of("Milk 1L").shops] == ["Greenleaf Market"];
    delete_receipt(3);
    names = [t.name for t in thing_rows()];
    assert "Coffee beans" not in names and "Milk 1L" in names;
    assert [s.name for s in shop_rows()] == ["Greenleaf Market"];
    try {
        delete_receipt(2);
        assert False;
    } except NotFound {}
}

test "a deleted receipt's number is not given again" {
    stock();
    delete_receipt(3);
    r = keep_receipt("Corner Store 24", "2026-06-02", [("Water", 1.0, 99, "drink")]);
    assert r.number == 4;
}

test "the box is kept in its file and read back the same" {
    stock();
    delete_receipt(1);
    path = os.path.join(tempfile.mkdtemp(), "receiptbox.json");
    save_box(path);
    before = [(r.number, r.date, r.shop, r.total) for r in receipt_rows()];
    things = [(t.name, t.category, t.times) for t in thing_rows()];
    clear_box();
    assert receipt_rows() == [];
    load_box(path);
    assert [(r.number, r.date, r.shop, r.total) for r in receipt_rows()] == before;
    assert [(t.name, t.category, t.times) for t in thing_rows()] == things;
    assert keep_receipt("X", "2026-07-01", []).number == 4;
}

test "a file that is no receipt box is refused" {
    path = os.path.join(tempfile.mkdtemp(), "receiptbox.json");
    with open(path, "w") as f {
        f.write("{not json");
    }
    try {
        load_box(path);
        assert False;
    } except BadBox {}
}

test "no file is an empty box" {
    stock();
    load_box(os.path.join(tempfile.mkdtemp(), "receiptbox.json"));
    assert receipt_rows() == [] and shop_rows() == [];
}
