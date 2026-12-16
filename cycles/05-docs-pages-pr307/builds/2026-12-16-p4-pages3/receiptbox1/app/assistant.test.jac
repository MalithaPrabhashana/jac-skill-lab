def fill {
    book = Book();
    book.add(
        "Greenleaf Market",
        "2026-05-03",
        [
            Line(thing="Milk 1L", qty=2.0, each=1.19, total=2.38, category="drink"),
            Line(thing="Bread", qty=1.0, each=2.40, total=2.40, category="food"),
        ],
    );
    book.add(
        "Corner Store 24",
        "2026-05-11",
        [Line(thing="Milk 1L", qty=1.0, each=1.45, total=1.45, category="drink")],
    );
}

test "every tool only reads, so the model may run them at once" {
    assert len(TOOLS) == 5;
    assert all([not t.alone for t in TOOLS]);
    assert sorted([t.name for t in TOOLS]) == [
        "list_receipts",
        "list_shops",
        "list_things",
        "prices",
        "spending",
    ];
}

test "the tools answer from the receipts kept" {
    fill();
    assert [s.name for s in list_shops()] == ["Corner Store 24", "Greenleaf Market"];
    assert [r.number for r in list_receipts(month="2026-05", shop="corner")] == [2];
    drinks = {s.key: s.total for s in spending(month="2026-05", by_what="category")};
    assert drinks["drink"] == 3.83;
    assert [(p.shop, p.lowest) for p in prices("milk")] == [
        ("Greenleaf Market", 1.19),
        ("Corner Store 24", 1.45),
    ];
    assert [t.thing for t in list_things(category="food")] == ["Bread"];
}

test "a tool gives the model JSON it can read" {
    fill();
    shown = [t for t in TOOLS if t.name == "spending"][0].call({"month": "2026-05"});
    assert "4.78" in str(shown.value) or "6.23" in str(shown.value);
}

test "the assistant is told the date, and that it only reads" {
    text = instructions();
    assert time.strftime("%Y-%m-%d") in text;
    assert "only read" in text;
}
