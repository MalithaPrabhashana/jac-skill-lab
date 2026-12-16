def sample_book -> Book {
    book = Book(path=":memory:");
    book.add(
        NewReceipt(
            shop="GREENLEAF MARKET",
            date="2026-05-03",
            lines=[
                NewLine(thing="Milk 1L", quantity=2, price=1.19, category=Category.FOOD),
                NewLine(thing="Bread", quantity=1, price=2.40, category=Category.FOOD),
                NewLine(thing="Dish soap", quantity=1, price=2.75, category=Category.HOUSEHOLD),
                NewLine(thing="Orange juice", quantity=1, price=2.99, category=Category.DRINK),
            ],
        ),
    );
    book.add(
        NewReceipt(
            shop="CORNER STORE 24",
            date="2026-05-11",
            lines=[
                NewLine(thing="Milk 1L", quantity=1, price=1.45, category=Category.FOOD),
                NewLine(thing="Cola 2L", quantity=2, price=1.89, category=Category.DRINK),
                NewLine(thing="Paper towels", quantity=1, price=4.20, category=Category.HOUSEHOLD),
            ],
        ),
    );
    book.add(
        NewReceipt(
            shop="Greenleaf  Market",
            date="2026-06-01",
            lines=[
                NewLine(thing="milk 1l", quantity=3, price=1.09, category=Category.FOOD),
                NewLine(thing="Coffee beans", quantity=1, price=8.50, category=Category.DRINK),
            ],
        ),
    );
    return book;
}

test "receipts added by hand are kept with their shop, date and lines" {
    book = sample_book();
    receipts = book.receipts();
    assert [r.receipt for r in receipts] == [1, 2, 3];
    assert receipts[0].shop == "GREENLEAF MARKET" and receipts[0].date == "2026-05-03";
    assert receipts[0].lines == 4 and receipts[0].total == 10.52;
    assert receipts[1].total == 9.43;
    lines = book.lines(2);
    assert [l.thing for l in lines] == ["Milk 1L", "Cola 2L", "Paper towels"];
    assert lines[1].quantity == 2 and lines[1].price == 1.89 and lines[1].total == 3.78;
    assert lines[1].category == "drink";
}

test "a shop or a thing written another way is the same one" {
    book = sample_book();
    assert [s.shop for s in book.shops()] == ["CORNER STORE 24", "GREENLEAF MARKET"];
    assert book.things().count("Milk 1L") == 1 and "milk 1l" not in book.things();
    greenleaf = book.shops()[1];
    assert greenleaf.receipts == 2 and greenleaf.spent == 22.29;
}

test "receipts of one month" {
    book = sample_book();
    assert [r.receipt for r in book.receipts("2026-05")] == [1, 2];
    assert book.receipts("2026-07") == [];
}

test "spending in all, in a month, by shop and by category" {
    book = sample_book();
    assert book.spent().total == 31.72;
    assert book.spent("2026-05").total == 19.95;
    by_shop = book.spent("2026-05", "shop");
    assert [(p.name, p.spent) for p in by_shop.parts] == [
        ("GREENLEAF MARKET", 10.52),
        ("CORNER STORE 24", 9.43),
    ];
    by_cat = book.spent("", "category");
    assert dict([(p.name, p.spent) for p in by_cat.parts]) == {
        "food": 9.5,
        "drink": 15.27,
        "household": 6.95,
    };
    assert book.spent("2026-05", "category").parts[0].name == "household";
    assert book.spent("2027-01").total == 0.0;
}

test "where a thing was bought, with the lowest and highest price" {
    book = sample_book();
    found = book.where("milk");
    assert len(found) == 1 and found[0].thing == "Milk 1L" and found[0].category == "food";
    places = found[0].places;
    assert [p.shop for p in places] == ["GREENLEAF MARKET", "CORNER STORE 24"];
    assert places[0].lowest == 1.09 and places[0].highest == 1.19 and places[0].times == 2;
    assert places[1].lowest == 1.45 and places[1].highest == 1.45;
    assert [b.thing for b in book.where("MILK 1L")] == ["Milk 1L"];
}

test "where a thing nobody bought is a wrong name" {
    book = sample_book();
    try {
        book.where("caviar");
        assert False;
    } except BookError as e {
        assert "caviar" in str(e);
    }
}

test "deleting a receipt takes what only it mentions, and nothing else" {
    book = sample_book();
    gone = book.delete(2);
    assert gone.shops == ["CORNER STORE 24"];
    assert gone.things == ["Cola 2L", "Paper towels"];
    assert [s.shop for s in book.shops()] == ["GREENLEAF MARKET"];
    assert "Milk 1L" in book.things() and "Cola 2L" not in book.things();
    assert [r.receipt for r in book.receipts()] == [1, 3];
    assert [p.shop for p in book.where("milk")[0].places] == ["GREENLEAF MARKET"];
    gone_too = book.delete(1);
    assert gone_too.shops == [] and gone_too.things == ["Bread", "Dish soap", "Orange juice"];
    assert book.things() == ["Coffee beans", "Milk 1L"];
    assert book.spent().total == 11.77;
}

test "deleting a receipt that is not there is a wrong name" {
    book = sample_book();
    try {
        book.delete(42);
        assert False;
    } except BookError as e {
        assert "no receipt 42" in str(e);
    }
    assert len(book.receipts()) == 3;
}

test "a receipt that makes no sense is refused" {
    book = Book(path=":memory:");
    bad = [
        NewReceipt(shop="", date="2026-05-01", lines=[NewLine(thing="Tea", quantity=1, price=1.0)]),
        NewReceipt(
            shop="Shop", date="2026-13-01", lines=[NewLine(thing="Tea", quantity=1, price=1.0)]
        ),
        NewReceipt(shop="Shop", date="2026-05-01", lines=[]),
        NewReceipt(
            shop="Shop", date="2026-05-01", lines=[NewLine(thing="Tea", quantity=0, price=1.0)]
        ),
    ];
    for r in bad {
        try {
            book.add(r);
            assert False;
        } except BookError {}
    }
    assert book.receipts() == [] and book.shops() == [] and book.things() == [];
}

test "settings are kept until they are unset" {
    book = Book(path=":memory:");
    assert book.setting("model") == "";
    book.set_setting("model", "gpt-4.1-mini");
    book.set_setting("model", "gpt-5-mini");
    assert book.setting("model") == "gpt-5-mini";
    book.set_setting("model", "");
    assert book.setting("model") == "";
}

test "a photo read before is found by its digest" {
    book = Book(path=":memory:");
    id = book.add(
        NewReceipt(
            shop="Shop",
            date="2026-05-01",
            lines=[NewLine(thing="Tea", quantity=1, price=1.0)],
            digest="abc",
        ),
    );
    assert book.find_photo("abc") == id
        and book.find_photo("xyz") == 0
        and book.find_photo("") == 0;
}
