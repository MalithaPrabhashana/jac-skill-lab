glob asked: list[str] = [],
     seen_history: list[int] = [];

def stock;
def fake_ask(question: str, history: list[Message]) -> Iterator[ByEvent];

impl stock {
    add_receipt(
        "GREENLEAF MARKET",
        "2026-05-03",
        [
            NewLine(thing="Milk 1L", quantity=2.0, unit_price=1.19, total=2.38, category="drink"),
            NewLine(thing="Bread", quantity=1.0, unit_price=2.40, total=2.40, category="food"),
        ],
    );
    add_receipt(
        "CORNER STORE 24",
        "2026-05-11",
        [
            NewLine(thing="Milk 1L", quantity=1.0, unit_price=1.45, total=1.45, category="drink"),
            NewLine(thing="Cola 2L", quantity=2.0, unit_price=1.89, total=3.78, category="drink"),
        ],
    );
    add_receipt(
        "Greenleaf Market",
        "2026-06-01",
        [NewLine(thing="Bananas", quantity=6.0, unit_price=0.25, total=1.50, category="food")],
    );
}

impl fake_ask(question: str, history: list[Message]) -> Iterator[ByEvent] {
    asked.append(question);
    seen_history.append(len(history));
    for word in ["You ", "asked: ", question] {
        yield ByEvent(kind=ByEventKind.TEXT, text=word);
    }
    yield ByEvent(kind=ByEventKind.DONE, text="");
    history.append(Message(role="user", parts=[]));
    history.append(Message(role="assistant", parts=[]));
}

test "the tools read shops, receipts and things" {
    stock();
    assert [(s.name, s.receipts, s.spent) for s in list_shops()] == [
        ("CORNER STORE 24", 1, 5.23),
        ("GREENLEAF MARKET", 2, 6.28),
    ];
    assert [r.number for r in list_receipts("2026-05")] == [1, 2];
    assert [r.number for r in list_receipts(" 2026-06 ")] == [3];
    assert [(t.name, t.category, t.times) for t in list_things()] == [
        ("Bananas", "food", 1),
        ("Bread", "food", 1),
        ("Cola 2L", "drink", 1),
        ("Milk 1L", "drink", 2),
    ];
}

test "spending answers drinks in May, however the split is spelled" {
    stock();
    assert [(r.label, r.total) for r in spending("2026-05")] == [("total", 10.01)];
    for split in ["category", "categories", "Category"] {
        by_category = {r.label: r.total for r in spending("2026-05", split)};
        assert by_category["drink"] == 7.61, split;
    }
    assert [r.label for r in spending("", "shops")] == ["GREENLEAF MARKET", "CORNER STORE 24"];
    assert [r.label for r in spending("", "nonsense")] == ["total"];
}

test "prices say where milk is cheapest" {
    stock();
    found = prices("milk");
    assert len(found) == 1;
    assert [(p.shop, p.lowest, p.highest) for p in found[0].places] == [
        ("GREENLEAF MARKET", 1.19, 1.19),
        ("CORNER STORE 24", 1.45, 1.45),
    ];
    assert prices("caviar") == [];
}

test "purchases filter by month, shop, category and thing" {
    stock();
    assert [l.thing for l in purchases(category="drinks")] == ["Milk 1L", "Milk 1L", "Cola 2L"];
    assert [l.total for l in purchases(month="2026-05", shop="corner store 24")] == [1.45, 3.78];
    assert [l.shop for l in purchases(thing="bananas")] == ["GREENLEAF MARKET"];
    assert [l.thing for l in purchases(receipt=1)] == ["Milk 1L", "Bread"];
    assert purchases(category="household") == [];
}

test "the tools change nothing" {
    stock();
    before = [(r.number, r.total) for r in list_receipts()];
    list_shops();
    list_things();
    spending("2026-05", "shop");
    prices("milk");
    purchases(thing="milk");
    assert [(r.number, r.total) for r in list_receipts()] == before;
    assert len(list_things()) == 4;
}

test "a chat writes each answer as it comes, and keeps the conversation until it ends" {
    written: list[str] = [];
    history = converse(
        iter(["how much on drinks?", "", "  where is milk cheapest?  ", "quit", "never asked"]),
        fake_ask,
        lambda (text: str) { written.append(text) },
    );
    assert asked == ["how much on drinks?", "where is milk cheapest?"];
    assert seen_history == [0, 2];
    assert len(history) == 4;
    assert written == [
        "You ",
        "asked: ",
        "how much on drinks?",
        "\n",
        "You ",
        "asked: ",
        "where is milk cheapest?",
        "\n",
    ];
}

test "a chat ends at the end of its input" {
    written: list[str] = [];
    history = converse(iter(["hello"]), fake_ask, lambda (text: str) { written.append(text) });
    assert len(history) == 2 and asked == ["hello"];
}
