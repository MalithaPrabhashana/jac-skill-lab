import tempfile;

def sample_book -> Book {
    book = Book(path=os.path.join(tempfile.mkdtemp(), "receiptbox.json"));
    book.add(
        "Greenleaf Market",
        "2026-05-03",
        [
            Line(thing="Milk 1L", qty=2.0, each=1.19, total=2.38, category="drink"),
            Line(thing="Bread", qty=1.0, each=2.40, total=2.40, category="food"),
            Line(thing="Dish soap", qty=1.0, each=2.75, total=2.75, category="household"),
        ],
    );
    book.add(
        "Corner Store 24",
        "2026-05-11",
        [
            Line(thing="milk 1l", qty=1.0, each=1.45, total=1.45, category="food"),
            Line(thing="Cola 2L", qty=2.0, each=1.89, total=3.78, category="drink"),
        ],
    );
    book.add(
        "greenleaf market",
        "2026-06-01",
        [
            Line(thing="Milk 1L", qty=1.0, each=1.25, total=1.25, category="drink"),
            Line(thing="Eggs", qty=1.0, each=3.20, total=3.20, category="food"),
        ],
    );
    return book;
}

test "receipts are numbered and listed oldest first" {
    book = sample_book();
    rows = book.receipts();
    assert [r.number for r in rows] == [1, 2, 3];
    assert rows[0].shop == "Greenleaf Market";
    assert rows[0].total == 7.53;
    assert [l.thing for l in rows[1].lines] == ["Milk 1L", "Cola 2L"];
    assert [r.number for r in book.receipts(month="2026-05")] == [1, 2];
    assert [r.number for r in book.receipts(shop="GREENLEAF market")] == [1, 3];
}

test "shops and things are shared, matched without case" {
    book = sample_book();
    shops = book.shops();
    assert [s.name for s in shops] == ["Corner Store 24", "Greenleaf Market"];
    assert shops[1].receipts == 2;
    assert shops[1].spent == 11.98;
    assert shops[1].last == "2026-06-01";
    milk = [t for t in book.things() if t.thing == "Milk 1L"];
    assert len(milk) == 1 and milk[0].qty == 4.0 and milk[0].category == "drink";
}

test "spent in all, by month, by shop and by category" {
    book = sample_book();
    assert book.spent()[0].total == 17.21;
    assert book.spent()[0].receipts == 3;
    may = book.spent(month="2026-05");
    assert may[0].total == 12.76 and may[0].receipts == 2;
    assert book.spent(month="2027-01")[0].total == 0.0;
    by_shop = {s.key: s.total for s in book.spent(by_what="shop")};
    assert by_shop == {"Greenleaf Market": 11.98, "Corner Store 24": 5.23};
    by_cat = {s.key: s.total for s in book.spent(month="2026-05", by_what="category")};
    assert by_cat == {"drink": 7.61, "food": 2.40, "household": 2.75};
}

test "where gives each shop's lowest and highest price for one" {
    book = sample_book();
    rows = book.where("MILK 1l");
    assert [(p.shop, p.lowest, p.highest, p.times) for p in rows] == [
        ("Greenleaf Market", 1.19, 1.25, 2),
        ("Corner Store 24", 1.45, 1.45, 1),
    ];
    assert [p.thing for p in book.where("milk")] == ["Milk 1L", "Milk 1L"];
    assert book.where("caviar") == [];
}

test "delete takes the receipt, and shops and things no other receipt mentions" {
    book = sample_book();
    assert book.delete(2);
    assert not book.delete(2);
    assert [r.number for r in book.receipts()] == [1, 3];
    assert [s.name for s in book.shops()] == ["Greenleaf Market"];
    assert sorted([t.thing for t in book.things()]) == ["Bread", "Dish soap", "Eggs", "Milk 1L"];
    assert book.delete(1);
    assert sorted([t.thing for t in book.things()]) == ["Eggs", "Milk 1L"];
    assert [s.name for s in book.shops()] == ["Greenleaf Market"];
    assert book.delete(3);
    assert book.shops() == [] and book.things() == [];
}

test "what is saved is loaded again, numbers included" {
    book = sample_book();
    book.delete(1);
    book.save();
    again = Book(path=book.path);
    again.load();
    assert [r.number for r in again.receipts()] == [2, 3];
    assert again.spent()[0].total == 9.68;
    assert again.add("Kiosk", "2026-06-02", []) == 4;
}

test "dates and months are checked" {
    assert valid_month("2026-05") and not valid_month("2026-13") and not valid_month("May");
    assert valid_date("2026-05-03")
        and not valid_date("2026-05-32")
        and not valid_date("03/05/2026");
}
