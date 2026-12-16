import os;
import tempfile;

def fresh_book -> Book {
    return open_book(os.path.join(tempfile.mkdtemp(), "receiptbox.json"));
}

def line(thing: str, quantity: float, unit_price: float, category: Category) -> LineRead {
    return LineRead(
        thing=thing,
        quantity=quantity,
        unit_price=unit_price,
        amount=round(quantity * unit_price, 2),
        category=category,
    );
}

def three_receipts(book: Book) {
    add_receipt(
        book,
        ReceiptRead(
            shop="Greenleaf Market",
            date="2026-05-03",
            lines=[
                line("Milk 1L", 2.0, 1.19, Category.DRINK),
                line("Bread", 1.0, 2.40, Category.FOOD),
                line("Dish soap", 1.0, 2.75, Category.HOUSEHOLD),
            ],
        ),
    );
    add_receipt(
        book,
        ReceiptRead(
            shop="Corner Store",
            date="2026-05-11",
            lines=[
                line("milk 1l", 1.0, 1.35, Category.DRINK),
                line("Batteries", 1.0, 4.50, Category.OTHER),
            ],
        ),
    );
    add_receipt(
        book,
        ReceiptRead(
            shop="GREENLEAF  market",
            date="2026-06-01",
            lines=[
                line("Milk 1L", 1.0, 1.09, Category.DRINK),
                line("Apples 1kg", 1.0, 3.10, Category.FOOD),
            ],
        ),
    );
}

test "a new book is empty" {
    fresh_book();
    assert shop_totals() == [];
    assert receipt_summaries() == [];
    assert spending().total == 0.0;
}

test "receipts are numbered and listed oldest first" {
    three_receipts(fresh_book());
    rs = receipt_summaries();
    assert [r.number for r in rs] == [1, 2, 3];
    assert [r.shop for r in rs] == ["Greenleaf Market", "Corner Store", "Greenleaf Market"];
    assert rs[0].things == 3 and rs[0].total == 7.53;
    assert [r.number for r in receipt_summaries("2026-05")] == [1, 2];
}

test "a shop is one shop however its name is written" {
    three_receipts(fresh_book());
    shops = shop_totals();
    assert [s.name for s in shops] == ["Corner Store", "Greenleaf Market"];
    assert shops[1].receipts == 2 and shops[1].spent == 11.72;
}

test "spending in all, by month, by shop and by category" {
    three_receipts(fresh_book());
    assert spending().total == 17.57;
    may = spending("2026-05", "category");
    assert may.total == 13.38 and may.receipts == 2;
    assert {p.name: p.amount for p in may.parts} == {
        "drink": 3.73,
        "food": 2.4,
        "household": 2.75,
        "other": 4.5,
    };
    by_shop = spending("", "shop");
    assert [(p.name, p.amount) for p in by_shop.parts] == [
        ("Greenleaf Market", 11.72),
        ("Corner Store", 5.85),
    ];
    assert spending("2026-07").receipts == 0;
}

test "where a thing was bought, with its lowest and highest price" {
    three_receipts(fresh_book());
    milk = where_bought("milk 1l");
    assert len(milk) == 1 and milk[0].thing == "Milk 1L";
    assert [(s.shop, s.lowest, s.highest, s.times) for s in milk[0].shops] == [
        ("Greenleaf Market", 1.09, 1.19, 2),
        ("Corner Store", 1.35, 1.35, 1),
    ];
    assert [t.thing for t in where_bought("MILK")] == ["Milk 1L"];
    assert where_bought("cheese") == [];
}

test "deleting a receipt takes what only it mentions, and nothing else" {
    book = fresh_book();
    three_receipts(book);
    gone = delete_receipt(book, 2);
    assert gone.shop == "Corner Store" and gone.total == 5.85;
    assert [s.name for s in shop_totals()] == ["Greenleaf Market"];
    assert thing_names() == ["Apples 1kg", "Bread", "Dish soap", "Milk 1L"];
    assert [r.number for r in receipt_summaries()] == [1, 3];
    delete_receipt(book, 3);
    assert [s.name for s in shop_totals()] == ["Greenleaf Market"];
    assert thing_names() == ["Bread", "Dish soap", "Milk 1L"];
    assert [s.shop for s in where_bought("milk")[0].shops] == ["Greenleaf Market"];
}

test "deleting a receipt that is not kept is refused" {
    book = fresh_book();
    three_receipts(book);
    try {
        delete_receipt(book, 9);
        assert False;
    } except NotFound as e {
        assert str(e) == "there is no receipt 9";
    }
    assert len(receipt_summaries()) == 3;
}

test "what is saved is there when the book is opened again" {
    book = fresh_book();
    three_receipts(book);
    delete_receipt(book, 1);
    save_book(book);
    again = open_book(book.path);
    assert again.next_number == 4;
    assert [r.number for r in receipt_summaries()] == [2, 3];
    assert spending().total == 10.04;
    detail = receipt_detail(3);
    assert detail is not None;
    assert [(l.thing, l.quantity, l.unit_price, l.category) for l in detail.lines] == [
        ("Milk 1L", 1.0, 1.09, "drink"),
        ("Apples 1kg", 1.0, 3.1, "food"),
    ];
    add_receipt(again, ReceiptRead(shop="Corner Store", date="2026-06-02", lines=[]));
    assert receipt_summaries()[-1].number == 4;
}

test "a file that is not a book is refused" {
    path = os.path.join(tempfile.mkdtemp(), "receiptbox.json");
    with open(path, "w") as f {
        f.write("not json");
    }
    try {
        open_book(path);
        assert False;
    } except Unreadable as e {
        assert "is not a Receiptbox file" in str(e);
    }
}
